# Store listings (SPEC Faz 6)

Where each store stands (checklist and log): `STATUS_IOS.md`,
`STATUS_ANDROID.md`.

Drafts in the fastlane layout, so `deliver` (App Store) and `supply`
(Google Play) can upload them later:

- `ios/<locale>/`: `name`, `subtitle`, `keywords`, `promotional_text`,
  `description`, `privacy_url`, `support_url`. Folder names are App Store
  Connect locales (`ar-SA`, not `ar`); `tools/app_store/listing.py` uploads
  every folder and copies `en-US` to `en-GB`, `en-AU` and `en-CA`. The
  primary language is English: a storefront with no listing in its
  languages shows the primary one.
- `ios/review_notes.txt`: what App Review reads (how to test, the parental
  gate, the monthly packs hidden until their day). `listing.py` uploads it
  with the review contact; keep it true when the app changes.
- Only tr and en mention narration (the other languages have no audio) and
  only tr lists the Türkiye path. The six other languages are my
  translations and link the English privacy and support pages.
- `android/<locale>/`: `title`, `short_description`, `full_description`
  (Play locale names: `tr-TR`, `ja-JP`, `ar`…). The full description is the
  iOS one with the subscription sentence pointing at Google Play instead of
  the App Store; change both together.

Limits: name/title/subtitle 30, keywords 100, promotional text 170, Play
short description 80, descriptions 4000 characters. All drafts fit.

## Before submitting

- Privacy and support URLs point at the GitHub Pages site
  (https://ufukgunes.github.io/hayalo/); the contact address in `site/` is
  ufukgunes@msn.com.
- The descriptions list the four paths (55 lessons, dinosaurs included; the
  Turkish one adds the "Türkiye'den" path), the My World scenes and
  narration. Update them when content changes.
- Monthly packs with a `from` date in `content/paths.json` (space, fairy
  tales) are not in the texts until they are out. On a pack's day: change
  the promotional text (it can change any time) and put the pack in the
  description with the next app version.
- The iOS app is iPhone-only for the first release (no iPad screenshots
  needed). iPad support can be added later, never removed again.
- Screenshots: made by a tool from the real app (see below).
- `python -I tools/app_store/status.py` reads the App Store record and
  lists what is still missing before the version can be sent to review.

## Rules the texts follow

- "İlk ders ücretsiz" / "The first lesson is free", never just "free"
  (SPEC §9).
- Subscription terms (renewal, how to cancel) are in the description, as
  App Review asks for auto-renewing subscriptions.
- No other app's or character's name in the keywords.

## Answers for the store forms

| Question | Answer |
|---|---|
| App Store category | Kids, age band **6–8** (SPEC says 6–10; Apple's bands are 5 and under / 6–8 / 9–11, so pick one) |
| App Privacy ("nutrition label") | Data Not Collected |
| Age rating | 4+ (no violence, no user content shared, no web access) |
| Play target age groups | 6–8 and 9–12 (Families policy) |
| Play Data safety | No data collected, no data shared |
| Ads | No |
| Contains in-app purchases | Yes: `family_monthly`, `family_yearly` (7-day trial), `family_lifetime` |

## Screenshots

`flutter test tool/store_screenshots.dart` (from `apps/mobile`) drives the
real app through a lesson, a photo, My World and the parents' area and
writes `apps/mobile/build/store/` (not committed):

- `ios/<locale>/`: 1290×2796 (the 6.9"/6.7" iPhone set, no alpha), a caption
  over each screen. `python -I tools/app_store/screenshots.py` uploads them.
- `play/<locale>/`: 1242×2208 (9:16), and `play/feature_graphic.png`
  (1024×500). Uploaded by hand in Play Console (store listing).

Languages: en, tr, it, pl, id. A language without screenshots shows the
default language's (English) in both stores; ja, ko and ar need their fonts
in the tool first. The drawings in the pictures are the lessons' own
drawings, coloured in and run through the app's real pipeline; the scene art
and mascot are still the placeholders drawn in code. Make them again after
the art or the texts change.

## Google Play

- App record: "Hayalo: Draw & Animate", `com.guneslabs.hayalo`, default
  language en-US, free, in the personal developer account "GunesLabs". A
  personal account must run a closed test with 12 testers for 14 days before
  it may publish to production.
- The bundle: `flutter build appbundle --release --target-platform
  android-arm64 --build-number=N` from `apps/mobile` (N must grow with every
  upload). It is signed with the upload key in
  `%USERPROFILE%\.hayalo\android\` (`tools/android_signing/upload_key.py`
  makes it once; keep a copy, it is not in the repository). Check the result:
  `unzip -l build/app/outputs/bundle/release/app-release.aab | grep "\.so"`
  must list `arm64-v8a` only, `libdartcv.so` included.
- arm64 only for now: 32-bit phones and tablets cannot install it. Each
  further ABI needs its own OpenCV build (about 25 minutes and 3 GB).
- Products mirror the App Store: subscriptions `family_yearly` (base plan +
  a 7-day free trial offer for new subscribers) and `family_monthly`, the
  one-time product `family_lifetime`; prices as in
  `tools/app_store/products.py`. They can only be created after a bundle with
  the billing permission has been uploaded.
