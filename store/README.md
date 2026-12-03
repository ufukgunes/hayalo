# Store listings (SPEC Faz 6)

Drafts in the fastlane layout, so `deliver` (App Store) and `supply`
(Google Play) can upload them later:

- `ios/<locale>/`: `name`, `subtitle`, `keywords`, `promotional_text`,
  `description`, `privacy_url`, `support_url`. Folder names are App Store
  Connect locales (`ar-SA`, not `ar`); `tools/app_store/listing.py` uploads
  every folder and copies `en-US` to `en-GB`, `en-AU` and `en-CA`. The
  primary language is English: a storefront with no listing in its
  languages shows the primary one.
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
- Screenshots: not made yet (see below).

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

Required: iPhone 6.9" (1290×2796 is accepted), iPad 13" only if iPad is
supported, Play phone screenshots (9:16). The widget-test screenshots in
`apps/mobile/build/screens/` are not usable (emoji render as boxes, and
the scene art and mascot are still placeholders). Take them on a device
once the art is final.
