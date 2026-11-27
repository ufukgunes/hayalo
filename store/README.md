# Store listings (SPEC Faz 6)

Drafts in the fastlane layout, so `deliver` (App Store) and `supply`
(Google Play) can upload them later:

- `ios/<locale>/`: `name`, `subtitle`, `keywords`, `promotional_text`,
  `description`, `privacy_url`, `support_url`.
- `android/<locale>/`: `title`, `short_description`, `full_description`.

Limits: name/title/subtitle 30, keywords 100, promotional text 170, Play
short description 80, descriptions 4000 characters. All drafts fit.

## Before submitting

- Replace `PRIVACY_URL` and `SUPPORT_URL` (the `site/` pages once they are
  published) and `CONTACT_EMAIL` in `site/`.
- The descriptions list the 15 sea lessons and do not mention narration:
  add it once the recordings are in.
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
| Contains in-app purchases | Yes: `family_monthly`, `family_yearly` (3-day trial), `family_lifetime` |

## Screenshots

Required: iPhone 6.9" (1290×2796 is accepted), iPad 13" only if iPad is
supported, Play phone screenshots (9:16). The widget-test screenshots in
`apps/mobile/build/screens/` are not usable (emoji render as boxes, and
the scene art and mascot are still placeholders). Take them on a device
once the art is final.
