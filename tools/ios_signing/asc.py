"""App Store signing without a Mac, through the App Store Connect API.

Needs (outside the repo, never printed or committed):
  %USERPROFILE%\\.hayalo\\app-store-connect.env
      ASC_KEY_ID=...        (App Store Connect > Users and Access > Integrations,
      ASC_ISSUER_ID=...      a Team Key with the Admin role)
      APPLE_TEAM_ID=...     (developer.apple.com > Membership)
  %USERPROFILE%\\.hayalo\\AuthKey_<ASC_KEY_ID>.p8   (downloaded once from Apple)
and openssl on PATH (Git for Windows has it).

usage:
  python -I tools/ios_signing/asc.py check
      Lists what the key can see: apps, the bundle id, distribution
      certificates and profiles. Changes nothing.
  python -I tools/ios_signing/asc.py setup
      Registers com.guneslabs.hayalo (if missing), creates an Apple
      Distribution certificate (private key made here, kept in
      %USERPROFILE%\\.hayalo\\ios\\) and an App Store profile "Hayalo App Store".
  python -I tools/ios_signing/asc.py secrets OWNER/REPO
      Stores the certificate, profile and API key as GitHub Actions secrets
      (gh CLI) for .github/workflows/ios.yml.
  python -I tools/ios_signing/asc.py testflight
      Makes the internal TestFlight group "Ev" (every build) and adds the
      team's App Store Connect users to it.

The certificate expires after a year: run `setup` again (it makes a new one
and a new profile), then `secrets`.
"""
import base64
import json
import os
import pathlib
import secrets as pysecrets
import subprocess
import sys
import time
import urllib.error
import urllib.request

sys.stdout.reconfigure(encoding="utf-8")

HOME = pathlib.Path(os.environ["USERPROFILE"]) / ".hayalo"
OUT = HOME / "ios"
BUNDLE_ID = "com.guneslabs.hayalo"
APP_NAME = "Hayalo"
PROFILE_NAME = "Hayalo App Store"
API = "https://api.appstoreconnect.apple.com/v1"


def config():
    values = {}
    for raw in (HOME / "app-store-connect.env").read_text(encoding="utf-8-sig").splitlines():
        if "=" in raw and not raw.lstrip().startswith("#"):
            k, v = raw.split("=", 1)
            values[k.strip()] = v.strip()
    for key in ("ASC_KEY_ID", "ASC_ISSUER_ID", "APPLE_TEAM_ID"):
        if not values.get(key):
            sys.exit(f"{key} missing in {HOME / 'app-store-connect.env'}")
    return values


def key_file(cfg):
    path = HOME / f"AuthKey_{cfg['ASC_KEY_ID']}.p8"
    if not path.exists():
        sys.exit(f"missing {path}")
    return path


def b64url(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def der_to_raw(sig):
    """ECDSA DER signature (openssl) -> 64-byte r||s (JWT ES256)."""
    assert sig[0] == 0x30
    i = 2 if sig[1] < 0x80 else 2 + (sig[1] & 0x7F)
    parts = []
    for _ in range(2):
        assert sig[i] == 0x02
        n = sig[i + 1]
        parts.append(int.from_bytes(sig[i + 2:i + 2 + n], "big").to_bytes(32, "big"))
        i += 2 + n
    return parts[0] + parts[1]


_tokens = {}


def token(cfg):
    """A token lives 19 minutes; reuse it for 15 (one openssl run per token)."""
    now = int(time.time())
    cached = _tokens.get(cfg["ASC_KEY_ID"])
    if cached and now - cached[0] < 900:
        return cached[1]
    _tokens[cfg["ASC_KEY_ID"]] = (now, _new_token(cfg, now))
    return _tokens[cfg["ASC_KEY_ID"]][1]


def _new_token(cfg, now):
    header = b64url(json.dumps({"alg": "ES256", "kid": cfg["ASC_KEY_ID"], "typ": "JWT"}).encode())
    payload = b64url(json.dumps({
        "iss": cfg["ASC_ISSUER_ID"], "iat": now, "exp": now + 1140,  # 1200 (the limit) is refused since Dec 2026
        "aud": "appstoreconnect-v1"}).encode())
    signing_input = f"{header}.{payload}".encode()
    sig = subprocess.run(
        ["openssl", "dgst", "-sha256", "-sign", str(key_file(cfg))],
        input=signing_input, capture_output=True, check=True).stdout
    return f"{header}.{payload}.{b64url(der_to_raw(sig))}"


def call(cfg, method, path, body=None):
    req = urllib.request.Request(
        path if path.startswith("http") else API + path,
        method=method,
        data=None if body is None else json.dumps(body).encode(),
        headers={"Authorization": f"Bearer {token(cfg)}", "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            raw = r.read()
            return json.loads(raw) if raw else {}
    except urllib.error.HTTPError as e:
        detail = e.read().decode(errors="replace")
        try:
            detail = "; ".join(f"{x.get('title')}: {x.get('detail')}" for x in json.loads(detail)["errors"])
        except Exception:
            pass
        sys.exit(f"{method} {path} -> HTTP {e.code}: {detail}")


def bundle(cfg):
    found = call(cfg, "GET", f"/bundleIds?filter[identifier]={BUNDLE_ID}")["data"]
    return next((b for b in found if b["attributes"]["identifier"] == BUNDLE_ID), None)


def dist_certs(cfg):
    data = call(cfg, "GET", "/certificates?limit=200")["data"]
    return [c for c in data if c["attributes"]["certificateType"] in ("DISTRIBUTION", "IOS_DISTRIBUTION")]


def check(cfg):
    apps = call(cfg, "GET", "/apps?limit=200")["data"]
    print("apps:", [(a["attributes"]["name"], a["attributes"]["bundleId"]) for a in apps] or "none")
    b = bundle(cfg)
    print("bundle id:", "registered" if b else "not registered", BUNDLE_ID)
    for c in dist_certs(cfg):
        a = c["attributes"]
        print("distribution certificate:", a["certificateType"], a.get("displayName"), "expires", a.get("expirationDate"))
    profiles = call(cfg, "GET", "/profiles?limit=200")["data"]
    for p in profiles:
        a = p["attributes"]
        print("profile:", a["name"], a["profileType"], a["profileState"])
    print("hayalo app record:", "yes" if any(a["attributes"]["bundleId"] == BUNDLE_ID for a in apps)
          else "no (create it in App Store Connect > Apps > +)")


def openssl(*args, **kw):
    subprocess.run(["openssl", *args], check=True, capture_output=True, **kw)


def setup(cfg):
    OUT.mkdir(parents=True, exist_ok=True)
    b = bundle(cfg)
    if not b:
        b = call(cfg, "POST", "/bundleIds", {"data": {"type": "bundleIds", "attributes": {
            "identifier": BUNDLE_ID, "name": APP_NAME, "platform": "IOS"}}})["data"]
        print("registered bundle id", BUNDLE_ID)
    else:
        print("bundle id already registered")

    key = OUT / "distribution.key"
    csr = OUT / "distribution.csr"
    openssl("req", "-new", "-newkey", "rsa:2048", "-nodes", "-keyout", str(key),
            "-out", str(csr), "-subj", f"/CN={APP_NAME} Distribution/C=TR")
    csr_body = "".join(l for l in csr.read_text().splitlines() if "-----" not in l)
    cert = call(cfg, "POST", "/certificates", {"data": {"type": "certificates", "attributes": {
        "certificateType": "DISTRIBUTION", "csrContent": csr_body}}})["data"]
    der = OUT / "distribution.cer"
    der.write_bytes(base64.b64decode(cert["attributes"]["certificateContent"]))
    pem = OUT / "distribution.pem"
    openssl("x509", "-inform", "DER", "-in", str(der), "-out", str(pem))
    password = pysecrets.token_hex(16)
    (OUT / "p12-password.txt").write_text(password, encoding="utf-8")
    # 3DES/SHA1 so macOS `security import` accepts it (OpenSSL 3 defaults fail there).
    openssl("pkcs12", "-export", "-inkey", str(key), "-in", str(pem),
            "-out", str(OUT / "distribution.p12"), "-passout", f"file:{OUT / 'p12-password.txt'}",
            "-keypbe", "PBE-SHA1-3DES", "-certpbe", "PBE-SHA1-3DES", "-macalg", "sha1")
    print("created distribution certificate, expires", cert["attributes"].get("expirationDate"))

    for p in call(cfg, "GET", "/profiles?limit=200")["data"]:
        if p["attributes"]["name"] == PROFILE_NAME:
            call(cfg, "DELETE", f"/profiles/{p['id']}")
            print("deleted old profile", PROFILE_NAME)
    profile = call(cfg, "POST", "/profiles", {"data": {"type": "profiles",
        "attributes": {"name": PROFILE_NAME, "profileType": "IOS_APP_STORE"},
        "relationships": {
            "bundleId": {"data": {"type": "bundleIds", "id": b["id"]}},
            "certificates": {"data": [{"type": "certificates", "id": cert["id"]}]}}}})["data"]
    (OUT / "hayalo_appstore.mobileprovision").write_bytes(
        base64.b64decode(profile["attributes"]["profileContent"]))
    print("created profile", PROFILE_NAME, "in", OUT)


def testflight(cfg):
    """Internal TestFlight group that gets every build, with every App Store
    Connect user of the team in it (internal testers need no beta review)."""
    apps = call(cfg, "GET", f"/apps?filter[bundleId]={BUNDLE_ID}")["data"]
    if not apps:
        sys.exit("no app record for " + BUNDLE_ID)
    app_id = apps[0]["id"]
    groups = call(cfg, "GET", f"/apps/{app_id}/betaGroups?limit=50")["data"]
    group = next((g for g in groups if g["attributes"].get("isInternalGroup")), None)
    if not group:
        group = call(cfg, "POST", "/betaGroups", {"data": {"type": "betaGroups",
            "attributes": {"name": "Ev", "isInternalGroup": True, "hasAccessToAllBuilds": True},
            "relationships": {"app": {"data": {"type": "apps", "id": app_id}}}}})["data"]
        print("created internal group", group["attributes"]["name"])
    else:
        print("internal group exists:", group["attributes"]["name"])
    present = {t["attributes"].get("email") for t in
               call(cfg, "GET", f"/betaGroups/{group['id']}/betaTesters?limit=200")["data"]}
    for user in call(cfg, "GET", "/users?limit=50")["data"]:
        a = user["attributes"]
        email = a.get("username")
        if not email or email in present:
            continue
        call(cfg, "POST", "/betaTesters", {"data": {"type": "betaTesters",
            "attributes": {"email": email, "firstName": a.get("firstName", ""), "lastName": a.get("lastName", "")},
            "relationships": {"betaGroups": {"data": [{"type": "betaGroups", "id": group["id"]}]}}}})
        print("added tester:", a.get("firstName", ""), "(" + ", ".join(a.get("roles", [])) + ")")


def store_secrets(cfg, repo):
    def put(name, value):
        subprocess.run(["gh", "secret", "set", name, "--repo", repo], input=value.encode(),
                       check=True, capture_output=True)
        print("secret set:", name)

    put("APPLE_TEAM_ID", cfg["APPLE_TEAM_ID"])
    put("ASC_KEY_ID", cfg["ASC_KEY_ID"])
    put("ASC_ISSUER_ID", cfg["ASC_ISSUER_ID"])
    put("ASC_KEY_P8", key_file(cfg).read_text(encoding="utf-8").strip())
    put("IOS_DIST_P12", base64.b64encode((OUT / "distribution.p12").read_bytes()).decode())
    put("IOS_DIST_P12_PASSWORD", (OUT / "p12-password.txt").read_text(encoding="utf-8").strip())
    put("IOS_APPSTORE_PROFILE",
        base64.b64encode((OUT / "hayalo_appstore.mobileprovision").read_bytes()).decode())


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] not in ("check", "setup", "secrets", "testflight"):
        sys.exit(__doc__)
    cfg = config()
    if sys.argv[1] == "check":
        check(cfg)
    elif sys.argv[1] == "setup":
        setup(cfg)
    elif sys.argv[1] == "testflight":
        testflight(cfg)
    else:
        if len(sys.argv) != 3:
            sys.exit("usage: asc.py secrets OWNER/REPO")
        store_secrets(cfg, sys.argv[2])
