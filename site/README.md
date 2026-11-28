# site

Hand-written pages for GitHub Pages (SPEC §9): home, privacy policy and
support, in Turkish (root) and English (`en/`). Plain HTML + one stylesheet:
no scripts, web fonts or third-party requests.

`tools/site_gen` (SPEC §11) copies these pages and adds one page and one
printable worksheet (PDF) per lesson and language, the lesson indexes
(`cizim/`, `en/draw/`), `sitemap.xml` and `robots.txt`. The whole site is
written to `build/site/` (not committed: the PDFs would bloat the repo):

    dart run tools/site_gen/bin/site_gen.dart --base-url https://…/

`.github/workflows/pages.yml` builds and publishes it on every push to
`main` (enable GitHub Pages with "GitHub Actions" as the source). The home
pages link to `cizim/` and `en/draw/`, which exist only in the built site.

Before publishing, replace every placeholder:

- `CONTACT_EMAIL`: the support address (privacy and support pages).
- The "coming soon" note on both home pages: the store buttons, once the
  listings are live. The lesson pages get them from site_gen's
  `--app-store-url` and `--play-url` (add them to the Pages workflow).

The privacy policy describes what the app does today. Update it (and its
date) together with any change to what the app stores or sends.
