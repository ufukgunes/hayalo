"""Creates and prices Hayalo's in-app products in App Store Connect (SPEC §8)
through the App Store Connect API. Safe to run again: existing products are
kept; missing parts are added and prices that differ from PRICES are changed.

usage:
  python -I tools/app_store/products.py apply [SCREENSHOT.png]
      SCREENSHOT is the paywall, shown to App Review for every product
      (uploaded only where none is set yet).

Pricing: every territory except EXCLUDED. The USA price is the base; other
territories get Apple's equalized price, except the ones listed under
"manual" (local currency; TUR exact, the others the nearest price point).

Uses the key from tools/ios_signing/asc.py (%USERPROFILE%\\.hayalo\\).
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
V2 = "https://api.appstoreconnect.apple.com/v2"

BASE = "USA"
# China mainland needs an ICP filing, a security assessment and an AIGC
# declaration before an app may be sold there.
EXCLUDED = {"CHN"}
EXACT = {"USA", "TUR"}  # prices the user chose; anywhere else the nearest point is fine
PRICES = {
    "family_monthly": {"USA": "7.99",
                       "manual": {"TUR": "139.99", "BRA": "19.90", "IND": "199", "IDN": "49000", "EGY": "149.99"}},
    "family_yearly": {"USA": "39.99",
                      "manual": {"TUR": "699.99", "BRA": "99.90", "IND": "999", "IDN": "249000", "EGY": "749.99"}},
    "family_lifetime": {"USA": "79.99",
                        "manual": {"TUR": "999.99", "BRA": "199.90", "IND": "1999", "IDN": "499000", "EGY": "1499.99"}},
}
def english_copies(texts):
    """The other English storefronts get the en-US texts (as in listing.py)."""
    return texts | {copy: texts["en-US"] for copy in ("en-GB", "en-AU", "en-CA")}


# Group display name and the app name shown in the subscription settings, per
# locale (the app names match store/ios/<locale>/name.txt).
GROUP = {"reference": "Hayalo Aile", "names": english_copies({
    "tr": ("Hayalo Aile", "Hayalo: Çiz, Canlansın"),
    "en-US": ("Hayalo Family", "Hayalo: Draw & Animate"),
    "it": ("Hayalo Famiglia", "Hayalo: Disegna e anima"),
    "pl": ("Hayalo Rodzina", "Hayalo: Rysuj i ożywiaj"),
    "id": ("Hayalo Keluarga", "Hayalo: Gambar & Hidupkan"),
    "ja": ("Hayalo ファミリー", "Hayalo: かいた絵がうごきだす"),
    "ko": ("Hayalo 가족", "Hayalo: 그림이 살아나요"),
    "ar-SA": ("Hayalo للعائلة", "Hayalo: ارسم وحرّك رسمتك")})}
_ALL = {"tr": "Tüm dersler, 5 çocuğa kadar", "en-US": "All lessons, up to 5 children",
        "it": "Tutte le lezioni, fino a 5 bambini", "pl": "Wszystkie lekcje, do 5 dzieci",
        "id": "Semua pelajaran, hingga 5 anak", "ja": "すべてのレッスン、お子さま5人まで",
        "ko": "모든 수업, 아이 최대 5명", "ar-SA": "كل الدروس، حتى 5 أطفال"}
_FAMILY = {"tr": "Aile", "en-US": "Family", "it": "Famiglia", "pl": "Rodzina", "id": "Keluarga",
           "ja": "ファミリー", "ko": "가족", "ar-SA": "العائلة"}
_YEARLY = {"tr": "Yıllık", "en-US": "Yearly", "it": "Annuale", "pl": "Rocznie", "id": "Tahunan",
           "ja": "年額", "ko": "연간", "ar-SA": "سنوي"}
_MONTHLY = {"tr": "Aylık", "en-US": "Monthly", "it": "Mensile", "pl": "Miesięcznie", "id": "Bulanan",
            "ja": "月額", "ko": "월간", "ar-SA": "شهري"}
SUBSCRIPTIONS = [
    {"productId": "family_yearly", "name": "Family Yearly", "period": "ONE_YEAR", "level": 1,
     "trial": "ONE_WEEK",
     "texts": english_copies({l: (f"{_FAMILY[l]} – {_YEARLY[l]}", _ALL[l]) for l in _ALL})},
    {"productId": "family_monthly", "name": "Family Monthly", "period": "ONE_MONTH", "level": 1,
     "trial": None,
     "texts": english_copies({l: (f"{_FAMILY[l]} – {_MONTHLY[l]}", _ALL[l]) for l in _ALL})},
]
LIFETIME = {"productId": "family_lifetime", "name": "Family Lifetime",
            "texts": english_copies({
                "tr": ("Aile – Ömür boyu", "Tüm dersler kalıcı, 5 çocuğa kadar"),
                "en-US": ("Family – Lifetime", "All lessons for good, up to 5 kids"),
                "it": ("Famiglia – Per sempre", "Tutte le lezioni per sempre, fino a 5 figli"),
                "pl": ("Rodzina – Na zawsze", "Wszystkie lekcje na zawsze, do 5 dzieci"),
                "id": ("Keluarga – Selamanya", "Semua pelajaran selamanya, hingga 5 anak"),
                "ja": ("ファミリー – 買い切り", "すべてのレッスンをずっと、5人まで"),
                "ko": ("가족 – 평생", "모든 수업 평생 이용, 아이 최대 5명"),
                "ar-SA": ("العائلة – للأبد", "كل الدروس للأبد، حتى 5 أطفال")})}
REVIEW_NOTE = ("Unlocks every lesson for all child profiles on the device. The paywall "
               "opens from the map (locked lessons) or after the first lesson, behind a "
               "parental gate (a multiplication or a number written in words).")


def rel(kind, id_):
    return {"data": {"type": kind, "id": id_}}


def all_pages(cfg, path):
    out, included = [], []
    while path:
        page = call(cfg, "GET", path)
        out += page["data"]
        included += page.get("included", [])
        path = page.get("links", {}).get("next")
    return out, included


def territories(cfg):
    data, _ = all_pages(cfg, "/territories?limit=200")
    return sorted(t["id"] for t in data if t["id"] not in EXCLUDED)


def pick_point(cfg, points_path, territory, price):
    """(point id, customer price) for `price` in `territory`."""
    points, _ = all_pages(cfg, f"{points_path}?filter[territory]={territory}&limit=200")
    exact = [p for p in points if float(p["attributes"]["customerPrice"]) == float(price)]
    if exact:
        return exact[0]["id"], exact[0]["attributes"]["customerPrice"]
    near = sorted(points, key=lambda p: abs(float(p["attributes"]["customerPrice"]) - float(price)))
    if territory in EXACT or not near:
        sys.exit(f"no {territory} price point {price}; nearest: "
                 + ", ".join(p["attributes"]["customerPrice"] for p in near[:6]))
    print(f"  {territory}: {price} is not a price point, using {near[0]['attributes']['customerPrice']}")
    return near[0]["id"], near[0]["attributes"]["customerPrice"]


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


def subscription_targets(cfg, sid, pid, where):
    """{territory: (point id, price)}: equalized from the USA price, manual where set."""
    base_id, base_price = pick_point(cfg, f"/subscriptions/{sid}/pricePoints", BASE, PRICES[pid]["USA"])
    eq, _ = all_pages(cfg, f"/subscriptionPricePoints/{base_id}/equalizations?limit=200&include=territory")
    targets = {BASE: (base_id, base_price)}
    for p in eq:
        t = p["relationships"]["territory"]["data"]["id"]
        targets[t] = (p["id"], p["attributes"]["customerPrice"])
    for t, price in PRICES[pid]["manual"].items():
        targets[t] = pick_point(cfg, f"/subscriptions/{sid}/pricePoints", t, price)
    return {t: v for t, v in targets.items() if t in where}


def apply(cfg, png):
    app = call(cfg, "GET", f"/apps?filter[bundleId]={asc.BUNDLE_ID}")["data"][0]["id"]
    where = territories(cfg)
    print(len(where), "territories (all but", ", ".join(sorted(EXCLUDED)) + ")")

    groups = call(cfg, "GET", f"/apps/{app}/subscriptionGroups?limit=50")["data"]
    group = next((g for g in groups if g["attributes"]["referenceName"] == GROUP["reference"]), None)
    if not group:
        group = call(cfg, "POST", "/subscriptionGroups", {"data": {"type": "subscriptionGroups",
            "attributes": {"referenceName": GROUP["reference"]},
            "relationships": {"app": rel("apps", app)}}})["data"]
        print("created subscription group", GROUP["reference"])
    have = {l["attributes"]["locale"]: l for l in
            call(cfg, "GET", f"/subscriptionGroups/{group['id']}/subscriptionGroupLocalizations")["data"]}
    for locale, (name, app_name) in GROUP["names"].items():
        attrs = {"name": name, "customAppName": app_name}
        if locale not in have:
            call(cfg, "POST", "/subscriptionGroupLocalizations", {"data": {
                "type": "subscriptionGroupLocalizations", "attributes": {**attrs, "locale": locale},
                "relationships": {"subscriptionGroup": rel("subscriptionGroups", group["id"])}}})
            print("  group localization", locale)
        elif any(have[locale]["attributes"].get(k) != v for k, v in attrs.items()):
            lid = have[locale]["id"]
            call(cfg, "PATCH", f"/subscriptionGroupLocalizations/{lid}", {"data": {
                "type": "subscriptionGroupLocalizations", "id": lid, "attributes": attrs}})
            print("  group localization updated", locale)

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
            print("subscription", pid)
        sid = sub["id"]
        ensure_localizations(cfg, f"/subscriptions/{sid}/subscriptionLocalizations",
                             "subscriptionLocalizations", "subscription", "subscriptions", sid, spec["texts"])

        # Availability first: a price is refused for a territory the
        # subscription is not available in.
        call(cfg, "POST", "/subscriptionAvailabilities", {"data": {"type": "subscriptionAvailabilities",
            "attributes": {"availableInNewTerritories": True},
            "relationships": {"subscription": rel("subscriptions", sid),
                              "availableTerritories": {"data": [{"type": "territories", "id": t} for t in where]}}}})
        print("  available in", len(where), "territories")

        rows, inc = all_pages(cfg, f"/subscriptions/{sid}/prices?include=territory,subscriptionPricePoint&limit=200")
        point_price = {i["id"]: i["attributes"]["customerPrice"] for i in inc if i["type"] == "subscriptionPricePoints"}
        current = {}
        for p in rows:
            if not p["attributes"].get("startDate"):  # skip scheduled future changes
                current[p["relationships"]["territory"]["data"]["id"]] = \
                    point_price.get(p["relationships"]["subscriptionPricePoint"]["data"]["id"])
        changed = 0
        for t, (point, price) in subscription_targets(cfg, sid, pid, where).items():
            if t in current and current[t] is not None and float(current[t]) == float(price):
                continue
            call(cfg, "POST", "/subscriptionPrices", {"data": {"type": "subscriptionPrices",
                "attributes": {"startDate": None, "preserveCurrentPrice": False},
                "relationships": {"subscription": rel("subscriptions", sid),
                                  "subscriptionPricePoint": rel("subscriptionPricePoints", point),
                                  "territory": rel("territories", t)}}})
            changed += 1
        print(f"  prices set in {changed} territories (USA {PRICES[pid]['USA']}, "
              + ", ".join(f"{t} {p}" for t, p in PRICES[pid]["manual"].items()) + ")")

        if spec["trial"]:
            offers, inc = all_pages(cfg, f"/subscriptions/{sid}/introductoryOffers?include=territory&limit=200")
            offered = {o["relationships"]["territory"]["data"]["id"] for o in offers
                       if o["relationships"].get("territory", {}).get("data")}
            added = 0
            for t in where:
                if t in offered:
                    continue
                call(cfg, "POST", "/subscriptionIntroductoryOffers", {"data": {
                    "type": "subscriptionIntroductoryOffers",
                    "attributes": {"duration": spec["trial"], "offerMode": "FREE_TRIAL", "numberOfPeriods": 1},
                    "relationships": {"subscription": rel("subscriptions", sid),
                                      "territory": rel("territories", t)}}})
                added += 1
            print(f"  free trial {spec['trial']} added in {added} territories")

        shot = call(cfg, "GET", f"/subscriptions/{sid}/appStoreReviewScreenshot")["data"]
        if not shot and png:
            upload_screenshot(cfg, "subscriptionAppStoreReviewScreenshots", "subscription",
                              "subscriptions", sid, png)

    iaps = {i["attributes"]["productId"]: i for i in
            call(cfg, "GET", f"/apps/{app}/inAppPurchasesV2?limit=200")["data"]}
    pid = LIFETIME["productId"]
    iap = iaps.get(pid)
    if not iap:
        iap = call(cfg, "POST", f"{V2}/inAppPurchases", {"data": {
            "type": "inAppPurchases",
            "attributes": {"name": LIFETIME["name"], "productId": pid,
                           "inAppPurchaseType": "NON_CONSUMABLE", "familySharable": False,
                           "reviewNote": REVIEW_NOTE},
            "relationships": {"app": rel("apps", app)}}})["data"]
        print("created in-app purchase", pid)
    else:
        print("in-app purchase", pid)
    iid = iap["id"]
    ensure_localizations(cfg, f"{V2}/inAppPurchases/{iid}/inAppPurchaseLocalizations",
                         "inAppPurchaseLocalizations", "inAppPurchaseV2", "inAppPurchases", iid, LIFETIME["texts"])
    call(cfg, "POST", "/inAppPurchaseAvailabilities", {"data": {"type": "inAppPurchaseAvailabilities",
        "attributes": {"availableInNewTerritories": True},
        "relationships": {"inAppPurchase": rel("inAppPurchases", iid),
                          "availableTerritories": {"data": [{"type": "territories", "id": t} for t in where]}}}})
    print("  available in", len(where), "territories")
    # One schedule: USA is the base (Apple equalizes the rest), manual prices override.
    wanted = {BASE: PRICES[pid]["USA"], **PRICES[pid]["manual"]}
    manual, included = [], []
    for i, (t, price) in enumerate(wanted.items()):
        point, _ = pick_point(cfg, f"{V2}/inAppPurchases/{iid}/pricePoints", t, price)
        manual.append({"type": "inAppPurchasePrices", "id": f"${{p{i}}}"})
        included.append({"type": "inAppPurchasePrices", "id": f"${{p{i}}}", "attributes": {"startDate": None},
                         "relationships": {"inAppPurchasePricePoint": rel("inAppPurchasePricePoints", point)}})
    call(cfg, "POST", "/inAppPurchasePriceSchedules", {
        "data": {"type": "inAppPurchasePriceSchedules", "relationships": {
            "inAppPurchase": rel("inAppPurchases", iid),
            "baseTerritory": rel("territories", BASE),
            "manualPrices": {"data": manual}}},
        "included": included})
    print("  price schedule: base USA", PRICES[pid]["USA"], "+", ", ".join(PRICES[pid]["manual"]))
    shot = call(cfg, "GET", f"{V2}/inAppPurchases/{iid}/appStoreReviewScreenshot")["data"]
    if not shot and png:
        upload_screenshot(cfg, "inAppPurchaseAppStoreReviewScreenshots", "inAppPurchaseV2",
                          "inAppPurchases", iid, png)


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] != "apply":
        sys.exit(__doc__)
    apply(asc.config(), pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else None)
