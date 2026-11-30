"""Creates Hayalo's in-app products in App Store Connect (SPEC §8) through the
App Store Connect API. Safe to run again: existing products are kept and only
missing parts (localizations, price, availability, trial, review screenshot)
are added.

usage:
  python -I tools/app_store/products.py prices         TRY price points near the planned prices
  python -I tools/app_store/products.py apply SCREENSHOT.png
      SCREENSHOT is the paywall, shown to App Review for every product.

Uses the key from tools/ios_signing/asc.py (%USERPROFILE%\\.hayalo\\).
Territories: Türkiye only for the first release (SPEC Faz 6 soft launch);
add more in TERRITORIES and PRICES, then run `apply` again.
"""
import hashlib
import importlib.util
import pathlib
import sys
import urllib.request

sys.dont_write_bytecode = True
sys.stdout.reconfigure(encoding="utf-8")
_spec = importlib.util.spec_from_file_location(
    "asc", pathlib.Path(__file__).resolve().parents[1] / "ios_signing" / "asc.py")
asc = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(asc)
call = asc.call

TERRITORIES = ["TUR"]
# Customer prices per territory (local currency), SPEC §8 "elle düşük bölgesel fiyat".
PRICES = {
    "family_monthly": {"TUR": "139.99"},
    "family_yearly": {"TUR": "699.99"},
    "family_lifetime": {"TUR": "999.99"},
}
GROUP = {"reference": "Hayalo Aile", "names": {"tr": "Hayalo Aile", "en-US": "Hayalo Family"}}
SUBSCRIPTIONS = [
    {"productId": "family_yearly", "name": "Family Yearly", "period": "ONE_YEAR", "level": 1,
     "trial": "ONE_WEEK",
     "texts": {"tr": ("Aile – Yıllık", "Tüm dersler, 5 çocuğa kadar"),
               "en-US": ("Family – Yearly", "All lessons, up to 5 children")}},
    {"productId": "family_monthly", "name": "Family Monthly", "period": "ONE_MONTH", "level": 1,
     "trial": None,
     "texts": {"tr": ("Aile – Aylık", "Tüm dersler, 5 çocuğa kadar"),
               "en-US": ("Family – Monthly", "All lessons, up to 5 children")}},
]
LIFETIME = {"productId": "family_lifetime", "name": "Family Lifetime",
            "texts": {"tr": ("Aile – Ömür boyu", "Tüm dersler kalıcı, 5 çocuğa kadar"),
                      "en-US": ("Family – Lifetime", "All lessons for good, up to 5 kids")}}
REVIEW_NOTE = ("Unlocks every lesson for all child profiles on the device. The paywall "
               "opens from the map (locked lessons) or after the first lesson, behind a "
               "parental gate (a multiplication or a number written in words).")


def app_id(cfg):
    return call(cfg, "GET", f"/apps?filter[bundleId]={asc.BUNDLE_ID}")["data"][0]["id"]


def rel(kind, id_):
    return {"data": {"type": kind, "id": id_}}


def all_pages(cfg, path):
    out = []
    while path:
        page = call(cfg, "GET", path)
        out += page["data"]
        path = page.get("links", {}).get("next")
    return out


def price_point(cfg, points_path, territory, price):
    points = all_pages(cfg, f"{points_path}?filter[territory]={territory}&limit=200")
    for p in points:
        if p["attributes"]["customerPrice"] == price:
            return p["id"]
    near = sorted(points, key=lambda p: abs(float(p["attributes"]["customerPrice"]) - float(price)))[:6]
    sys.exit(f"no {territory} price point {price}; nearest: "
             + ", ".join(p["attributes"]["customerPrice"] for p in near))


def upload_screenshot(cfg, kind, rel_name, owner_kind, owner_id, png):
    data = png.read_bytes()
    shot = call(cfg, "POST", f"/{kind}", {"data": {"type": kind,
        "attributes": {"fileName": png.name, "fileSize": len(data)},
        "relationships": {rel_name: rel(owner_kind, owner_id)}}})["data"]
    for op in shot["attributes"]["uploadOperations"]:
        chunk = data[op["offset"]:op["offset"] + op["length"]]
        req = urllib.request.Request(op["url"], data=chunk, method=op["method"],
                                     headers={h["name"]: h["value"] for h in op["requestHeaders"]})
        urllib.request.urlopen(req, timeout=120).read()
    call(cfg, "PATCH", f"/{kind}/{shot['id']}", {"data": {"type": kind, "id": shot["id"],
        "attributes": {"uploaded": True, "sourceFileChecksum": hashlib.md5(data).hexdigest()}}})
    print("  review screenshot uploaded")


def ensure_localizations(cfg, existing_path, create_kind, owner_rel, owner_kind, owner_id, texts):
    have = {l["attributes"]["locale"] for l in call(cfg, "GET", existing_path)["data"]}
    for locale, (name, description) in texts.items():
        if locale in have:
            continue
        call(cfg, "POST", f"/{create_kind}", {"data": {"type": create_kind,
            "attributes": {"name": name, "description": description, "locale": locale},
            "relationships": {owner_rel: rel(owner_kind, owner_id)}}})
        print("  localization", locale)


def apply(cfg, png):
    app = app_id(cfg)

    groups = call(cfg, "GET", f"/apps/{app}/subscriptionGroups?limit=50")["data"]
    group = next((g for g in groups if g["attributes"]["referenceName"] == GROUP["reference"]), None)
    if not group:
        group = call(cfg, "POST", "/subscriptionGroups", {"data": {"type": "subscriptionGroups",
            "attributes": {"referenceName": GROUP["reference"]},
            "relationships": {"app": rel("apps", app)}}})["data"]
        print("created subscription group", GROUP["reference"])
    have = {l["attributes"]["locale"] for l in
            call(cfg, "GET", f"/subscriptionGroups/{group['id']}/subscriptionGroupLocalizations")["data"]}
    for locale, name in GROUP["names"].items():
        if locale not in have:
            call(cfg, "POST", "/subscriptionGroupLocalizations", {"data": {
                "type": "subscriptionGroupLocalizations", "attributes": {"name": name, "locale": locale},
                "relationships": {"subscriptionGroup": rel("subscriptionGroups", group["id"])}}})
            print("  group localization", locale)

    subs = {s["attributes"]["productId"]: s for s in
            call(cfg, "GET", f"/subscriptionGroups/{group['id']}/subscriptions?limit=50")["data"]}
    for spec in SUBSCRIPTIONS:
        pid = spec["productId"]
        sub = subs.get(pid)
        if not sub:
            sub = call(cfg, "POST", "/subscriptions", {"data": {"type": "subscriptions",
                "attributes": {"name": spec["name"], "productId": pid,
                               "subscriptionPeriod": spec["period"], "groupLevel": spec["level"],
                               "familySharable": False, "reviewNote": REVIEW_NOTE},
                "relationships": {"group": rel("subscriptionGroups", group["id"])}}})["data"]
            print("created subscription", pid)
        else:
            print("subscription exists", pid)
        sid = sub["id"]
        ensure_localizations(cfg, f"/subscriptions/{sid}/subscriptionLocalizations",
                             "subscriptionLocalizations", "subscription", "subscriptions", sid, spec["texts"])

        # Availability first: a price is refused for a territory the
        # subscription is not available in.
        try:
            call(cfg, "POST", "/subscriptionAvailabilities", {"data": {"type": "subscriptionAvailabilities",
                "attributes": {"availableInNewTerritories": False},
                "relationships": {"subscription": rel("subscriptions", sid),
                                  "availableTerritories": {"data": [{"type": "territories", "id": t}
                                                                    for t in TERRITORIES]}}}})
            print("  availability", TERRITORIES)
        except SystemExit as e:
            print("  availability not changed:", e)

        current = call(cfg, "GET", f"/subscriptions/{sid}/prices?include=territory,subscriptionPricePoint&limit=200")
        point_price = {i["id"]: i["attributes"]["customerPrice"] for i in current.get("included", [])
                       if i["type"] == "subscriptionPricePoints"}
        priced = {}
        for p in current["data"]:
            if p["attributes"].get("startDate"):
                continue  # a scheduled future change, not the current price
            priced[p["relationships"]["territory"]["data"]["id"]] = \
                point_price.get(p["relationships"]["subscriptionPricePoint"]["data"]["id"])
        for territory in TERRITORIES:
            wanted = PRICES[pid][territory]
            if territory in priced and float(priced[territory] or 0) == float(wanted):
                continue
            point = price_point(cfg, f"/subscriptions/{sid}/pricePoints", territory, wanted)
            call(cfg, "POST", "/subscriptionPrices", {"data": {"type": "subscriptionPrices",
                "attributes": {"startDate": None, "preserveCurrentPrice": False},
                "relationships": {"subscription": rel("subscriptions", sid),
                                  "subscriptionPricePoint": rel("subscriptionPricePoints", point),
                                  "territory": rel("territories", territory)}}})
            print("  price", territory, PRICES[pid][territory])

        if spec["trial"]:
            offers = call(cfg, "GET", f"/subscriptions/{sid}/introductoryOffers?include=territory&limit=200")["data"]
            offered = {o["relationships"]["territory"]["data"]["id"] for o in offers
                       if o["relationships"].get("territory", {}).get("data")}
            for territory in TERRITORIES:
                if territory in offered:
                    continue
                call(cfg, "POST", "/subscriptionIntroductoryOffers", {"data": {
                    "type": "subscriptionIntroductoryOffers",
                    "attributes": {"duration": spec["trial"], "offerMode": "FREE_TRIAL", "numberOfPeriods": 1},
                    "relationships": {"subscription": rel("subscriptions", sid),
                                      "territory": rel("territories", territory)}}})
                print("  free trial", spec["trial"], territory)

        shot = call(cfg, "GET", f"/subscriptions/{sid}/appStoreReviewScreenshot")["data"]
        if not shot and png:
            upload_screenshot(cfg, "subscriptionAppStoreReviewScreenshots", "subscription",
                              "subscriptions", sid, png)

    iaps = {i["attributes"]["productId"]: i for i in
            call(cfg, "GET", f"/apps/{app}/inAppPurchasesV2?limit=200")["data"]}
    pid = LIFETIME["productId"]
    iap = iaps.get(pid)
    if not iap:
        iap = call(cfg, "POST", "https://api.appstoreconnect.apple.com/v2/inAppPurchases", {"data": {
            "type": "inAppPurchases",
            "attributes": {"name": LIFETIME["name"], "productId": pid,
                           "inAppPurchaseType": "NON_CONSUMABLE", "familySharable": False,
                           "reviewNote": REVIEW_NOTE},
            "relationships": {"app": rel("apps", app)}}})["data"]
        print("created in-app purchase", pid)
    else:
        print("in-app purchase exists", pid)
    iid = iap["id"]
    ensure_localizations(cfg, f"https://api.appstoreconnect.apple.com/v2/inAppPurchases/{iid}/inAppPurchaseLocalizations",
                         "inAppPurchaseLocalizations", "inAppPurchaseV2", "inAppPurchases", iid, LIFETIME["texts"])
    base_price = None
    try:
        schedule = call(cfg, "GET", f"https://api.appstoreconnect.apple.com/v2/inAppPurchases/{iid}/iapPriceSchedule").get("data")
        manual = call(cfg, "GET", f"/inAppPurchasePriceSchedules/{schedule['id']}/manualPrices"
                                  f"?include=inAppPurchasePricePoint&limit=50")
        prices_now = [i["attributes"]["customerPrice"] for i in manual.get("included", [])
                      if i["type"] == "inAppPurchasePricePoints"]
        base_price = prices_now[0] if prices_now else None
    except SystemExit as e:  # 404 until a schedule exists
        if "404" not in str(e):
            raise
    if base_price is None or float(base_price) != float(PRICES[pid][TERRITORIES[0]]):
        # Posting a schedule replaces the old one.
        base = TERRITORIES[0]
        point = price_point(cfg, f"https://api.appstoreconnect.apple.com/v2/inAppPurchases/{iid}/pricePoints",
                            base, PRICES[pid][base])
        call(cfg, "POST", "/inAppPurchasePriceSchedules", {
            "data": {"type": "inAppPurchasePriceSchedules", "relationships": {
                "inAppPurchase": rel("inAppPurchases", iid),
                "baseTerritory": rel("territories", base),
                "manualPrices": {"data": [{"type": "inAppPurchasePrices", "id": "${price}"}]}}},
            "included": [{"type": "inAppPurchasePrices", "id": "${price}",
                          "attributes": {"startDate": None},
                          "relationships": {"inAppPurchasePricePoint": rel("inAppPurchasePricePoints", point)}}]})
        print("  price", base, PRICES[pid][base])
    try:
        call(cfg, "POST", "/inAppPurchaseAvailabilities", {"data": {"type": "inAppPurchaseAvailabilities",
            "attributes": {"availableInNewTerritories": False},
            "relationships": {"inAppPurchase": rel("inAppPurchases", iid),
                              "availableTerritories": {"data": [{"type": "territories", "id": t}
                                                                for t in TERRITORIES]}}}})
        print("  availability", TERRITORIES)
    except SystemExit as e:
        print("  availability not changed:", e)
    shot = call(cfg, "GET", f"https://api.appstoreconnect.apple.com/v2/inAppPurchases/{iid}/appStoreReviewScreenshot")["data"]
    if not shot and png:
        upload_screenshot(cfg, "inAppPurchaseAppStoreReviewScreenshots", "inAppPurchaseV2",
                          "inAppPurchases", iid, png)


def prices(cfg):
    """Shows TRY price points around the planned prices (uses any subscription)."""
    app = app_id(cfg)
    groups = call(cfg, "GET", f"/apps/{app}/subscriptionGroups?limit=50")["data"]
    subs = call(cfg, "GET", f"/subscriptionGroups/{groups[0]['id']}/subscriptions")["data"] if groups else []
    if not subs:
        sys.exit("run apply first (price points hang off a product)")
    points = all_pages(cfg, f"/subscriptions/{subs[0]['id']}/pricePoints?filter[territory]=TUR&limit=200")
    values = sorted(float(p["attributes"]["customerPrice"]) for p in points)
    print("TUR price points between 50 and 2500:",
          ", ".join(f"{v:.2f}" for v in values if 50 <= v <= 2500))


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] not in ("apply", "prices"):
        sys.exit(__doc__)
    cfg = asc.config()
    if sys.argv[1] == "prices":
        prices(cfg)
    else:
        apply(cfg, pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else None)
