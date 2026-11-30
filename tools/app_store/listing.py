"""Uploads the App Store listing from store/ios/<locale>/ and the answers in
store/README.md (category, Kids age band, age rating, content rights) through
the App Store Connect API. Safe to run again; it overwrites the listing of the
version that is still being prepared.

usage: python -I tools/app_store/listing.py

Not covered by the API, done in App Store Connect by hand: App Privacy
("Data Not Collected"), app price and availability, review contact details.
"""
import importlib.util
import pathlib
import sys

sys.dont_write_bytecode = True
sys.stdout.reconfigure(encoding="utf-8")
ROOT = pathlib.Path(__file__).resolve().parents[2]
_spec = importlib.util.spec_from_file_location("asc", ROOT / "tools" / "ios_signing" / "asc.py")
asc = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(asc)
call = asc.call

VERSION = "1.0.0"  # must match pubspec.yaml's version name
COPYRIGHT = "2026 Ufuk Güneş"
SITE = "https://ufukgunes.github.io/hayalo"
LOCALES = {"tr": ("tr", f"{SITE}/"), "en-US": ("en-US", f"{SITE}/en/")}  # store folder -> (ASC locale, marketing URL)
PRIMARY, SECONDARY = "EDUCATION", "ENTERTAINMENT"
KIDS_AGE_BAND = "SIX_TO_EIGHT"
# Nothing objectionable, no web access, no user content shared, no ads.
AGE_ENUMS = ["alcoholTobaccoOrDrugUseOrReferences", "contests", "gamblingSimulated",
             "gunsOrOtherWeapons", "horrorOrFearThemes", "matureOrSuggestiveThemes",
             "medicalOrTreatmentInformation", "profanityOrCrudeHumor",
             "sexualContentGraphicAndNudity", "sexualContentOrNudity",
             "violenceCartoonOrFantasy", "violenceRealistic",
             "violenceRealisticProlongedGraphicOrSadistic"]
AGE_FLAGS = ["advertising", "ageAssurance", "gambling", "healthOrWellnessTopics", "lootBox",
             "messagingAndChat", "parentalControls", "unrestrictedWebAccess",
             "userGeneratedContent", "sharedLocation", "socialMedia", "datingAndRelationships"]


def text(folder, name):
    return (ROOT / "store" / "ios" / folder / f"{name}.txt").read_text(encoding="utf-8").strip()


def upsert(path_list, kind, owner_rel, owner_kind, owner_id, locale, attrs):
    existing = {l["attributes"]["locale"]: l for l in call(cfg, "GET", path_list)["data"]}
    if locale in existing:
        lid = existing[locale]["id"]
        call(cfg, "PATCH", f"/{kind}/{lid}", {"data": {"type": kind, "id": lid, "attributes": attrs}})
        print("  updated", kind, locale)
    else:
        call(cfg, "POST", f"/{kind}", {"data": {"type": kind, "attributes": {"locale": locale, **attrs},
            "relationships": {owner_rel: {"data": {"type": owner_kind, "id": owner_id}}}}})
        print("  created", kind, locale)


cfg = asc.config()
app = call(cfg, "GET", f"/apps?filter[bundleId]={asc.BUNDLE_ID}")["data"][0]
call(cfg, "PATCH", f"/apps/{app['id']}", {"data": {"type": "apps", "id": app["id"],
    "attributes": {"contentRightsDeclaration": "DOES_NOT_USE_THIRD_PARTY_CONTENT"}}})
print("content rights: no third-party content")

info = next(i for i in call(cfg, "GET", f"/apps/{app['id']}/appInfos")["data"]
            if (i["attributes"].get("appStoreState") or i["attributes"].get("state")) != "READY_FOR_DISTRIBUTION")
call(cfg, "PATCH", f"/appInfos/{info['id']}", {"data": {"type": "appInfos", "id": info["id"],
    "relationships": {"primaryCategory": {"data": {"type": "appCategories", "id": PRIMARY}},
                      "secondaryCategory": {"data": {"type": "appCategories", "id": SECONDARY}}}}})
print("categories:", PRIMARY, SECONDARY)
for folder, (locale, _) in LOCALES.items():
    upsert(f"/appInfos/{info['id']}/appInfoLocalizations", "appInfoLocalizations", "appInfo", "appInfos",
           info["id"], locale, {"name": text(folder, "name"), "subtitle": text(folder, "subtitle"),
                                "privacyPolicyUrl": text(folder, "privacy_url")})

age = call(cfg, "GET", f"/appInfos/{info['id']}/ageRatingDeclaration")["data"]
attrs = {k: "NONE" for k in AGE_ENUMS} | {k: False for k in AGE_FLAGS} | {"kidsAgeBand": KIDS_AGE_BAND}
attrs = {k: v for k, v in attrs.items() if k in age["attributes"]}
call(cfg, "PATCH", f"/ageRatingDeclarations/{age['id']}", {"data": {"type": "ageRatingDeclarations",
    "id": age["id"], "attributes": attrs}})
print("age rating: nothing objectionable, Kids", KIDS_AGE_BAND)

version = next(v for v in call(cfg, "GET", f"/apps/{app['id']}/appStoreVersions")["data"]
               if v["attributes"]["appStoreState"] in ("PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED",
                                                       "REJECTED", "METADATA_REJECTED"))
call(cfg, "PATCH", f"/appStoreVersions/{version['id']}", {"data": {"type": "appStoreVersions",
    "id": version["id"], "attributes": {"versionString": VERSION, "copyright": COPYRIGHT}}})
print("version", VERSION, "copyright", COPYRIGHT)
for folder, (locale, marketing) in LOCALES.items():
    upsert(f"/appStoreVersions/{version['id']}/appStoreVersionLocalizations", "appStoreVersionLocalizations",
           "appStoreVersion", "appStoreVersions", version["id"], locale,
           {"description": text(folder, "description"), "keywords": text(folder, "keywords"),
            "promotionalText": text(folder, "promotional_text"),
            "supportUrl": text(folder, "support_url"), "marketingUrl": marketing})

# Free app (purchases are in-app), shown only in TERRITORIES (TR soft launch).
TERRITORIES = ["TUR"]
V2 = "https://api.appstoreconnect.apple.com/v2"
try:
    schedule = call(cfg, "GET", f"/apps/{app['id']}/appPriceSchedule").get("data")
    # A new app has an empty schedule: it only counts once it holds a price.
    has_price = bool(schedule) and bool(
        call(cfg, "GET", f"/appPriceSchedules/{schedule['id']}/manualPrices").get("data"))
except SystemExit as e:
    if "404" not in str(e):
        raise
    has_price = False
if not has_price:
    points = call(cfg, "GET", f"/apps/{app['id']}/appPricePoints?filter[territory]={TERRITORIES[0]}&limit=200")["data"]
    free = next(p for p in points if float(p["attributes"]["customerPrice"]) == 0)
    call(cfg, "POST", "/appPriceSchedules", {"data": {"type": "appPriceSchedules", "relationships": {
        "app": {"data": {"type": "apps", "id": app["id"]}},
        "baseTerritory": {"data": {"type": "territories", "id": TERRITORIES[0]}},
        "manualPrices": {"data": [{"type": "appPrices", "id": "${free}"}]}}},
        "included": [{"type": "appPrices", "id": "${free}", "attributes": {"startDate": None},
                      "relationships": {"appPricePoint": {"data": {"type": "appPricePoints", "id": free["id"]}}}}]})
    print("price: free")
else:
    print("price schedule exists")
try:
    # Every territory must be listed, available or not.
    every = [t["id"] for t in call(cfg, "GET", "/territories?limit=200")["data"]]
    call(cfg, "POST", f"{V2}/appAvailabilities", {"data": {"type": "appAvailabilities",
        "attributes": {"availableInNewTerritories": False},
        "relationships": {"app": {"data": {"type": "apps", "id": app["id"]}},
                          "territoryAvailabilities": {"data": [{"type": "territoryAvailabilities", "id": f"${{{t}}}"}
                                                               for t in every]}}},
        "included": [{"type": "territoryAvailabilities", "id": f"${{{t}}}",
                      "attributes": {"available": t in TERRITORIES, "releaseDate": None, "preOrderEnabled": False},
                      "relationships": {"territory": {"data": {"type": "territories", "id": t}}}}
                     for t in every]})
    print("availability:", TERRITORIES, "of", len(every), "territories")
except SystemExit as e:
    if "already exists" in str(e):
        print("availability exists (change it in App Store Connect > Pricing and Availability)")
    else:
        raise
