"""Uploads the App Store listing from store/ios/<locale>/ and the answers in
store/README.md (category, Kids age band, age rating, content rights) through
the App Store Connect API. Safe to run again; it overwrites the listing of the
version that is still being prepared.

usage: python -I tools/app_store/listing.py

Also sets the app free and available everywhere but EXCLUDED, selects the
newest processed build and fills in the App Review details (contact and
store/ios/review_notes.txt; the phone number comes from REVIEW_PHONE in
%USERPROFILE%\\.hayalo\\app-store-connect.env).

Not covered by the API, done in App Store Connect by hand: App Privacy
("Data Not Collected"), the EU trader status (DSA), the screenshots (not made
yet) and adding the first subscriptions to the version before sending it.
`status.py` lists what is still missing.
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
# A storefront with no listing in its languages shows the primary language,
# so it is English (the app record was created with Turkish).
PRIMARY_LOCALE = "en-US"
# ASC locale -> store folder. Every folder in store/ios is a locale of the same
# name; the other English storefronts reuse en-US.
LOCALES = {p.name: p.name for p in sorted((ROOT / "store" / "ios").iterdir()) if p.is_dir()}
LOCALES |= {copy: "en-US" for copy in ("en-GB", "en-AU", "en-CA")}
MARKETING = {"tr": f"{SITE}/"}  # the site is tr + en; everyone else gets the English page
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
for locale, folder in LOCALES.items():
    upsert(f"/appInfos/{info['id']}/appInfoLocalizations", "appInfoLocalizations", "appInfo", "appInfos",
           info["id"], locale, {"name": text(folder, "name"), "subtitle": text(folder, "subtitle"),
                                "privacyPolicyUrl": text(folder, "privacy_url")})
# Only once that locale has a listing.
if app["attributes"].get("primaryLocale") != PRIMARY_LOCALE:
    call(cfg, "PATCH", f"/apps/{app['id']}", {"data": {"type": "apps", "id": app["id"],
        "attributes": {"primaryLocale": PRIMARY_LOCALE}}})
print("primary language:", PRIMARY_LOCALE)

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
for locale, folder in LOCALES.items():
    upsert(f"/appStoreVersions/{version['id']}/appStoreVersionLocalizations", "appStoreVersionLocalizations",
           "appStoreVersion", "appStoreVersions", version["id"], locale,
           {"description": text(folder, "description"), "keywords": text(folder, "keywords"),
            "promotionalText": text(folder, "promotional_text"),
            "supportUrl": text(folder, "support_url"), "marketingUrl": MARKETING.get(locale, f"{SITE}/en/")})

# Free app (purchases are in-app). Available everywhere except EXCLUDED: China
# mainland needs an ICP filing, a security assessment and an AIGC declaration.
# The EU also needs the account's trader status (Business > Compliance > DSA).
EXCLUDED = {"CHN"}
V2 = "https://api.appstoreconnect.apple.com/v2"
every = [t["id"] for t in call(cfg, "GET", "/territories?limit=200")["data"]]
TERRITORIES = ["TUR"] + sorted(t for t in every if t not in EXCLUDED and t != "TUR")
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
    call(cfg, "POST", f"{V2}/appAvailabilities", {"data": {"type": "appAvailabilities",
        "attributes": {"availableInNewTerritories": True},
        "relationships": {"app": {"data": {"type": "apps", "id": app["id"]}},
                          "territoryAvailabilities": {"data": [{"type": "territoryAvailabilities", "id": f"${{{t}}}"}
                                                               for t in every]}}},
        "included": [{"type": "territoryAvailabilities", "id": f"${{{t}}}",
                      "attributes": {"available": t in TERRITORIES, "releaseDate": None, "preOrderEnabled": False},
                      "relationships": {"territory": {"data": {"type": "territories", "id": t}}}}
                     for t in every]})
    print("availability:", len(TERRITORIES), "of", len(every), "territories")
except SystemExit as e:
    if "already exists" not in str(e):
        raise
    # Change the existing one territory by territory.
    availability = call(cfg, "GET", f"/apps/{app['id']}/appAvailabilityV2")["data"]
    path = f"{V2}/appAvailabilities/{availability['id']}/territoryAvailabilities?include=territory&limit=200"
    changed = 0
    while path:
        page = call(cfg, "GET", path)
        for ta in page["data"]:
            t = ta["relationships"]["territory"]["data"]["id"]
            wanted = t in TERRITORIES
            if ta["attributes"]["available"] != wanted:
                call(cfg, "PATCH", f"/territoryAvailabilities/{ta['id']}", {"data": {
                    "type": "territoryAvailabilities", "id": ta["id"], "attributes": {"available": wanted}}})
                changed += 1
        path = page.get("links", {}).get("next")
    print(f"availability: {len(TERRITORIES)} of {len(every)} territories ({changed} changed)")

# The build App Review gets: the newest one that Apple finished processing.
# (The version's lessons are in the binary, monthly packs included, so an
# older build would leave a pack out on its day.)
builds = call(cfg, "GET", f"/builds?filter[app]={app['id']}&filter[preReleaseVersion.version]={VERSION}"
                          "&filter[processingState]=VALID&filter[expired]=false&sort=-uploadedDate&limit=1")["data"]
if builds:
    call(cfg, "PATCH", f"/appStoreVersions/{version['id']}/relationships/build",
         {"data": {"type": "builds", "id": builds[0]["id"]}})
    print("build:", builds[0]["attributes"]["version"])
else:
    print("build: none processed yet for", VERSION)

# Who App Review may call, and how to test (store/ios/review_notes.txt). The
# phone number is private: REVIEW_PHONE in app-store-connect.env, outside the
# repo. Without it the contact stays incomplete and the version cannot be sent.
review = {"contactFirstName": "Ufuk", "contactLastName": "Güneş", "contactEmail": "ufukgunes@msn.com",
          "demoAccountRequired": False,
          "notes": (ROOT / "store" / "ios" / "review_notes.txt").read_text(encoding="utf-8").strip()}
try:
    detail = call(cfg, "GET", f"/appStoreVersions/{version['id']}/appStoreReviewDetail").get("data")
except SystemExit as e:
    if "404" not in str(e):
        raise
    detail = None
if cfg.get("REVIEW_PHONE"):  # "+90 5xx xxx xx xx": Apple wants the + and the country code
    review["contactPhone"] = cfg["REVIEW_PHONE"]
if detail:
    call(cfg, "PATCH", f"/appStoreReviewDetails/{detail['id']}", {"data": {
        "type": "appStoreReviewDetails", "id": detail["id"], "attributes": review}})
    print("review details: updated")
elif "contactPhone" in review:
    call(cfg, "POST", "/appStoreReviewDetails", {"data": {"type": "appStoreReviewDetails", "attributes": review,
        "relationships": {"appStoreVersion": {"data": {"type": "appStoreVersions", "id": version["id"]}}}}})
    print("review details: created")
else:
    # Apple refuses to create them without a phone number.
    print("review details: NOT SET, add REVIEW_PHONE=+90… to", asc.HOME / "app-store-connect.env")
