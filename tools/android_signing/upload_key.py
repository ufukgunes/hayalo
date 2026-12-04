"""Makes the Play upload key for Hayalo, once.

usage: python -I tools/android_signing/upload_key.py

Writes, outside the repository (never printed or committed):
  %USERPROFILE%\\.hayalo\\android\\upload-keystore.jks
  %USERPROFILE%\\.hayalo\\android\\key.properties   (passwords, alias, path)
apps/mobile/android/app/build.gradle.kts signs release builds with it when
that file exists. An existing keystore is kept; only its fingerprints are
shown again.

Google holds the app signing key (Play App Signing); this key only proves
that an upload is ours. Keep a copy of the folder: without it an upload
needs a key reset through Play Console support.

Needs keytool (JAVA_HOME, the JDK Android Studio installs).
"""
import os
import pathlib
import secrets
import subprocess
import sys

sys.stdout.reconfigure(encoding="utf-8")
HOME = pathlib.Path(os.environ["USERPROFILE"]) / ".hayalo" / "android"
STORE = HOME / "upload-keystore.jks"
PROPS = HOME / "key.properties"
ALIAS = "upload"


def keytool(*args, password):
    exe = pathlib.Path(os.environ.get("JAVA_HOME", "")) / "bin" / "keytool.exe"
    return subprocess.run([str(exe) if exe.exists() else "keytool", *args],
                          env={**os.environ, "HAYALO_STORE_PASS": password},
                          capture_output=True, text=True, encoding="utf-8", errors="replace")


def read_password():
    for line in PROPS.read_text(encoding="utf-8").splitlines():
        if line.startswith("storePassword="):
            return line.split("=", 1)[1]
    sys.exit(f"no storePassword in {PROPS}")


def main():
    HOME.mkdir(parents=True, exist_ok=True)
    if STORE.exists():
        password = read_password()
        print("keystore exists:", STORE)
    else:
        password = secrets.token_urlsafe(24)
        made = keytool("-genkeypair", "-keystore", str(STORE), "-storetype", "PKCS12",
                       "-storepass:env", "HAYALO_STORE_PASS", "-keypass:env", "HAYALO_STORE_PASS",
                       "-alias", ALIAS, "-keyalg", "RSA", "-keysize", "2048", "-validity", "10000",
                       "-dname", "CN=Ufuk Gunes, O=GunesLabs, C=TR", password=password)
        if made.returncode != 0:
            sys.exit("keytool failed: " + made.stderr.strip()[:400])
        PROPS.write_text(
            f"storePassword={password}\nkeyPassword={password}\nkeyAlias={ALIAS}\n"
            f"storeFile={STORE.as_posix()}\n", encoding="utf-8")
        print("created", STORE)
    shown = keytool("-list", "-v", "-keystore", str(STORE), "-storepass:env", "HAYALO_STORE_PASS",
                    "-alias", ALIAS, password=password)
    for line in shown.stdout.splitlines():
        if "SHA1:" in line or "SHA256:" in line or "Valid from" in line or "Geçerlilik" in line:
            print(" ", line.strip())


if __name__ == "__main__":
    main()
