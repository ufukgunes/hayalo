"""Reads Hayalo's App Store Connect record and says what is still missing
before the version can be sent to App Review. Changes nothing.

usage: python -I tools/app_store/status.py

Not visible to the API, look in App Store Connect: the agreements (Paid
Apps), tax forms and bank account (Business), the EU trader status (DSA) and
the App Privacy answers.

Uses the key from tools/ios_signing/asc.py (%USERPROFILE%\\.hayalo\\).
"""
import importlib.util
import pathlib
import sys

sys.dont_write_bytecode = True
sys.stdout.reconfigure(encoding="utf-8")
_spec = importlib.util.spec_from_file_location(
    "asc", pathlib.Path(__file__).resolve().parents[1] / "ios_signing" / "asc.py")
asc = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(asc)
V2 = "https://api.appstoreconnect.apple.com/v2"

# What a version still being prepared may be called.
OPEN_STATES = ("PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED", "METADATA_REJECTED",
               "WAITING_FOR_REVIEW", "IN_REVIEW", "PENDING_DEVELOPER_RELEASE", "READY_FOR_REVIEW")
todo = []


def get(cfg, path):
    """The response, or None where the API refuses (it exits on errors)."""
    try:
        return asc.call(cfg, "GET", path)
    except SystemExit as e:
        print("   (", str(e)[:160], ")")
        return None


def pages(cfg, path):
    out, included = [], []
    while path:
        page = get(cfg, path)
        if not page:
            break
        out += page["data"] if isinstance(page["data"], list) else [page["data"]]
        included += page.get("included", [])
        path = page.get("links", {}).get("next")
    return out, included


def missing(what):
    todo.append(what)
    return "MISSING"


def builds(cfg, app):
    print("\nBuilds")
    rows, inc = pages(cfg, f"/builds?filter[app]={app}&sort=-uploadedDate&limit=6&include=preReleaseVersion,buildBetaDetail")
    versions = {i["id"]: i["attributes"]["version"] for i in inc if i["type"] == "preReleaseVersions"}
    beta = {i["id"]: i["attributes"] for i in inc if i["type"] == "buildBetaDetails"}
    for b in rows:
        a = b["attributes"]
        pv = b["relationships"]["preReleaseVersion"]["data"]
        bd = (b["relationships"].get("buildBetaDetail") or {}).get("data")
        detail = beta.get(bd["id"], {}) if bd else {}
        print(f"  {versions.get(pv['id']) if pv else '?'} ({a['version']}) {a['processingState']}"
              f"{' EXPIRED' if a.get('expired') else ''} | uploaded {a['uploadedDate'][:16]}"
              f" | encryption: {a.get('usesNonExemptEncryption')}"
              f" | TestFlight: {detail.get('internalBuildState')}/{detail.get('externalBuildState')}")
    return rows


def app_info(cfg, app):
    print("\nApp information")
    infos = get(cfg, f"/apps/{app}/appInfos?include=primaryCategory,secondaryCategory,ageRatingDeclaration")
    for info in infos["data"]:
        a = info["attributes"]
        r = info["relationships"]
        cat = lambda k: ((r.get(k) or {}).get("data") or {}).get("id")
        # The Kids band lives on the age rating declaration, not on the app info.
        age_id = ((r.get("ageRatingDeclaration") or {}).get("data") or {}).get("id")
        band = next((i["attributes"].get("kidsAgeBand") for i in infos.get("included", [])
                     if i["type"] == "ageRatingDeclarations" and i["id"] == age_id), None)
        print(f"  state {a.get('state') or a.get('appStoreState')} | age rating {a.get('appStoreAgeRating')}"
              f" | Kids band {band} | categories {cat('primaryCategory')}, {cat('secondaryCategory')}")
        if not cat("primaryCategory"):
            missing("primary category")
        locs, _ = pages(cfg, f"/appInfos/{info['id']}/appInfoLocalizations?limit=50")
        for l in sorted(locs, key=lambda l: l["attributes"]["locale"]):
            la = l["attributes"]
            flags = [k for k in ("name", "subtitle", "privacyPolicyUrl") if not la.get(k)]
            print(f"    {la['locale']:6} {la.get('name')} | {la.get('subtitle')}"
                  + (f" | {missing(la['locale'] + ' ' + ', '.join(flags))}: {', '.join(flags)}" if flags else ""))


def version(cfg, app, build_rows):
    print("\nVersion")
    versions, _ = pages(cfg, f"/apps/{app}/appStoreVersions?limit=10")
    for v in versions:
        a = v["attributes"]
        print(f"  {a['versionString']} {a['platform']} {a.get('appVersionState') or a['appStoreState']}"
              f" | release {a.get('releaseType')} | copyright {a.get('copyright')}")
    open_ = next((v for v in versions if v["attributes"]["appStoreState"] in OPEN_STATES), None)
    if not open_:
        print("  no version in preparation")
        return
    vid = open_["id"]
    if not open_["attributes"].get("copyright"):
        missing("copyright")

    build = get(cfg, f"/appStoreVersions/{vid}/build")
    chosen = (build or {}).get("data")
    newest = next((b for b in build_rows if b["attributes"]["processingState"] == "VALID"
                   and not b["attributes"].get("expired")), None)
    if chosen:
        print(f"  build: {chosen['attributes']['version']}"
              + ("" if not newest or newest["id"] == chosen["id"] else
                 f"  (NEWER valid build {newest['attributes']['version']} is not the selected one: "
                 + missing(f"select build {newest['attributes']['version']}") + ")"))
    else:
        print("  build:", missing("a build selected for the version"))

    review = get(cfg, f"/appStoreVersions/{vid}/appStoreReviewDetail")
    rd = ((review or {}).get("data") or {}).get("attributes")
    if not rd:
        print("  review details:", missing("review contact details (name, phone, e-mail)"))
    else:
        gaps = [k for k in ("contactFirstName", "contactLastName", "contactPhone", "contactEmail") if not rd.get(k)]
        print("  review details: contact", "complete" if not gaps else missing("review contact: " + ", ".join(gaps)),
              "| demo account required:", rd.get("demoAccountRequired"),
              "| notes:", "yes" if rd.get("notes") else "none")

    print("  localizations (description / keywords / promo / support / screenshots)")
    locs, _ = pages(cfg, f"/appStoreVersions/{vid}/appStoreVersionLocalizations?limit=50")
    for l in sorted(locs, key=lambda l: l["attributes"]["locale"]):
        la = l["attributes"]
        sets, _ = pages(cfg, f"/appStoreVersionLocalizations/{l['id']}/appScreenshotSets?include=appScreenshots&limit=50")
        shots = ", ".join(f"{s['attributes']['screenshotDisplayType']}×"
                          f"{len(s['relationships']['appScreenshots']['data'])}" for s in sets) or "none"
        gaps = [k for k in ("description", "keywords", "supportUrl") if not la.get(k)]
        print(f"    {la['locale']:6} {len(la.get('description') or ''):4} / {len(la.get('keywords') or ''):3} /"
              f" {len(la.get('promotionalText') or ''):3} / {'ok' if la.get('supportUrl') else '-'} / {shots}"
              + (f" | missing {', '.join(gaps)}" if gaps else ""))
        if gaps:
            missing(f"{la['locale']}: {', '.join(gaps)}")
        if not sets:
            missing(f"{la['locale']}: screenshots")
    return vid


def products(cfg, app):
    print("\nSubscriptions")
    groups, _ = pages(cfg, f"/apps/{app}/subscriptionGroups?limit=50")
    for g in groups:
        glocs, _ = pages(cfg, f"/subscriptionGroups/{g['id']}/subscriptionGroupLocalizations?limit=50")
        print(f"  group {g['attributes']['referenceName']} ({len(glocs)} languages)")
        subs, _ = pages(cfg, f"/subscriptionGroups/{g['id']}/subscriptions?limit=50")
        for s in subs:
            a = s["attributes"]
            locs, _ = pages(cfg, f"/subscriptions/{s['id']}/subscriptionLocalizations?limit=50")
            shot = get(cfg, f"/subscriptions/{s['id']}/appStoreReviewScreenshot")
            offers, _ = pages(cfg, f"/subscriptions/{s['id']}/introductoryOffers?limit=1")
            print(f"    {a['productId']:16} {a['state']} | {a['subscriptionPeriod']} | {len(locs)} languages"
                  f" | review screenshot {'yes' if (shot or {}).get('data') else 'NO'}"
                  f" | trial {'yes' if offers else 'no'} | family sharing {a.get('familySharable')}")
            if a["state"] == "MISSING_METADATA":
                missing(f"subscription {a['productId']}: metadata")
    print("\nIn-app purchases")
    iaps, _ = pages(cfg, f"/apps/{app}/inAppPurchasesV2?limit=50")
    for i in iaps:
        a = i["attributes"]
        locs, _ = pages(cfg, f"{V2}/inAppPurchases/{i['id']}/inAppPurchaseLocalizations?limit=50")
        shot = get(cfg, f"{V2}/inAppPurchases/{i['id']}/appStoreReviewScreenshot")
        print(f"    {a['productId']:16} {a['state']} | {a['inAppPurchaseType']} | {len(locs)} languages"
              f" | review screenshot {'yes' if (shot or {}).get('data') else 'NO'}")
        if a["state"] == "MISSING_METADATA":
            missing(f"in-app purchase {a['productId']}: metadata")


def availability(cfg, app):
    print("\nPrice and availability")
    schedule = get(cfg, f"/apps/{app}/appPriceSchedule?include=manualPrices,baseTerritory")
    if schedule and schedule.get("data"):
        base = ((schedule["data"]["relationships"].get("baseTerritory") or {}).get("data") or {}).get("id")
        print("  price schedule: yes, base territory", base)
    else:
        print("  price:", missing("app price (free)"))
    av = get(cfg, f"/apps/{app}/appAvailabilityV2")
    if av and av.get("data"):
        rows, _ = pages(cfg, f"{V2}/appAvailabilities/{av['data']['id']}/territoryAvailabilities?limit=200")
        on = [r for r in rows if r["attributes"]["available"]]
        print(f"  available in {len(on)} of {len(rows)} territories")
    else:
        print("  availability:", missing("territories"))


def testflight(cfg, app):
    print("\nTestFlight")
    groups, _ = pages(cfg, f"/apps/{app}/betaGroups?limit=50")
    for g in groups:
        a = g["attributes"]
        testers, _ = pages(cfg, f"/betaGroups/{g['id']}/betaTesters?limit=200&fields[betaTesters]=inviteType")
        print(f"  group {a['name']} | {'internal' if a.get('isInternalGroup') else 'external'}"
              f" | every build: {a.get('hasAccessToAllBuilds')} | testers: {len(testers)}")


def submissions(cfg, app):
    print("\nReview submissions")
    subs, _ = pages(cfg, f"/apps/{app}/reviewSubmissions?limit=10")
    for s in subs:
        a = s["attributes"]
        print(f"  {a.get('platform')} {a.get('state')} submitted {a.get('submittedDate')}")
    if not subs:
        print("  none yet")


def main():
    cfg = asc.config()
    app = asc.call(cfg, "GET", f"/apps?filter[bundleId]={asc.BUNDLE_ID}")["data"][0]
    a = app["attributes"]
    print(f"{a['name']} | {a['bundleId']} | primary language {a['primaryLocale']}"
          f" | content rights {a.get('contentRightsDeclaration')}")
    if not a.get("contentRightsDeclaration"):
        missing("content rights declaration")
    rows = builds(cfg, app["id"])
    app_info(cfg, app["id"])
    version(cfg, app["id"], rows)
    products(cfg, app["id"])
    availability(cfg, app["id"])
    testflight(cfg, app["id"])
    submissions(cfg, app["id"])
    print("\nStill missing (API view):")
    for t in todo:
        print("  -", t)
    if not todo:
        print("  nothing")
    print("\nCheck by hand in App Store Connect: agreements, tax and banking; the EU"
          "\ntrader status; App Privacy.")


if __name__ == "__main__":
    main()
