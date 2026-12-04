"""Uploads the App Store screenshots made by apps/mobile/tool/store_screenshots.dart
through the App Store Connect API.

usage: python -I tools/app_store/screenshots.py [DIR]
       DIR: a folder per App Store locale with the PNGs in name order
            (default apps/mobile/build/store/ios)

Each locale's iPhone set (6.9"/6.7", 1290×2796) is replaced by the folder's
pictures. A locale without a folder keeps what it has; one without any
screenshots shows the primary language's (en-US) in the store.

Uses the key from tools/ios_signing/asc.py (%USERPROFILE%\\.hayalo\\).
"""
import hashlib
import importlib.util
import pathlib
import sys
import time
import urllib.request

sys.dont_write_bytecode = True
sys.stdout.reconfigure(encoding="utf-8")
ROOT = pathlib.Path(__file__).resolve().parents[2]
_spec = importlib.util.spec_from_file_location("asc", ROOT / "tools" / "ios_signing" / "asc.py")
asc = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(asc)
call = asc.call

DISPLAY = "APP_IPHONE_67"  # the 6.9"/6.7" slot; smaller iPhones are scaled from it
OPEN_STATES = ("PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED", "METADATA_REJECTED")


def upload(cfg, set_id, png):
    data = png.read_bytes()
    shot = call(cfg, "POST", "/appScreenshots", {"data": {"type": "appScreenshots",
        "attributes": {"fileName": png.name, "fileSize": len(data)},
        "relationships": {"appScreenshotSet": {"data": {"type": "appScreenshotSets", "id": set_id}}}}})["data"]
    for op in shot["attributes"]["uploadOperations"]:
        chunk = data[op["offset"]:op["offset"] + op["length"]]
        req = urllib.request.Request(op["url"], data=chunk, method=op["method"],
                                     headers={h["name"]: h["value"] for h in op["requestHeaders"]})
        urllib.request.urlopen(req, timeout=300).read()
    call(cfg, "PATCH", f"/appScreenshots/{shot['id']}", {"data": {"type": "appScreenshots", "id": shot["id"],
        "attributes": {"uploaded": True, "sourceFileChecksum": hashlib.md5(data).hexdigest()}}})
    return shot["id"]


def main():
    folder = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "apps" / "mobile" / "build" / "store" / "ios"
    if not folder.is_dir():
        sys.exit(f"no folder {folder}")
    cfg = asc.config()
    app = call(cfg, "GET", f"/apps?filter[bundleId]={asc.BUNDLE_ID}")["data"][0]
    version = next(v for v in call(cfg, "GET", f"/apps/{app['id']}/appStoreVersions")["data"]
                   if v["attributes"]["appStoreState"] in OPEN_STATES)
    locs = {l["attributes"]["locale"]: l["id"] for l in call(
        cfg, "GET", f"/appStoreVersions/{version['id']}/appStoreVersionLocalizations?limit=50")["data"]}
    uploaded = []
    for locale_dir in sorted(p for p in folder.iterdir() if p.is_dir()):
        locale = locale_dir.name
        pngs = sorted(locale_dir.glob("*.png"))
        if locale not in locs:
            print(locale, "- no such listing language, skipped")
            continue
        if not pngs:
            continue
        sets = call(cfg, "GET", f"/appStoreVersionLocalizations/{locs[locale]}/appScreenshotSets?limit=50")["data"]
        found = next((s for s in sets if s["attributes"]["screenshotDisplayType"] == DISPLAY), None)
        if found:
            for old in call(cfg, "GET", f"/appScreenshotSets/{found['id']}/appScreenshots?limit=50")["data"]:
                call(cfg, "DELETE", f"/appScreenshots/{old['id']}")
            set_id = found["id"]
        else:
            set_id = call(cfg, "POST", "/appScreenshotSets", {"data": {"type": "appScreenshotSets",
                "attributes": {"screenshotDisplayType": DISPLAY},
                "relationships": {"appStoreVersionLocalization": {"data": {
                    "type": "appStoreVersionLocalizations", "id": locs[locale]}}}}})["data"]["id"]
        ids = [upload(cfg, set_id, png) for png in pngs]
        call(cfg, "PATCH", f"/appScreenshotSets/{set_id}/relationships/appScreenshots",
             {"data": [{"type": "appScreenshots", "id": i} for i in ids]})
        uploaded += ids
        print(locale, len(ids), "screenshots:", ", ".join(p.name for p in pngs))

    # Apple checks each picture after the upload (size, format).
    for _ in range(30):
        states = [call(cfg, "GET", f"/appScreenshots/{i}")["data"]["attributes"]["assetDeliveryState"] for i in uploaded]
        waiting = [s for s in states if s["state"] not in ("COMPLETE", "FAILED")]
        if not waiting:
            break
        time.sleep(5)
    bad = [s for s in states if s["state"] != "COMPLETE"]
    for s in bad:
        print("  NOT ACCEPTED:", s["state"], s.get("errors"))
    print("all accepted" if not bad else f"{len(bad)} not accepted")


if __name__ == "__main__":
    main()
