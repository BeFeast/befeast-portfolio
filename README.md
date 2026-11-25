# befeast-portfolio

[![License: Apache 2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)

BeFeast studio portfolio, served at [portfolio.befeast.com](https://portfolio.befeast.com).
Astro static site, no client JavaScript, hosted on Cloudflare Pages.

## Build

```bash
npm ci
npm run build        # -> dist/
npm run preview      # local server for dist/
npm run check        # astro check (types)
npm run check:dist   # fails if dist/ references internal hosts or ships a <script>
npm run check:links  # HTTP status of every external link in dist/index.html
```

Node 22.12 or newer.

## Content

One product = one file in `src/content/products/<slug>.yaml`. The schema lives in
`src/content.config.ts`. Screenshots go to `src/assets/screens/<file>.png` and are referenced by
filename from the product file; a missing screenshot renders a placeholder, never a broken build.

`enabled: false` keeps an entry out of the build (used for client work pending consent).

`scripts/contact-sheet.py out.html` builds one self-contained HTML page with every screenshot that
ships, for review before a deploy.

## Deploy

Direct upload uses Wrangler. Set `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_EMAIL` and
`CLOUDFLARE_API_KEY` in the operator environment before deploying.

```bash
scripts/deploy.sh                  # build, create the Pages project if missing, upload to production
scripts/deploy.sh --attach-domain  # attach portfolio.befeast.com and upsert the proxied CNAME
```

The CNAME always targets the project's real `*.pages.dev` subdomain as reported by the API, not an
assumed one. Run `--attach-domain` only after the `pages.dev` preview has been approved.

Cloudflare Web Analytics is injected at the edge for every proxied host on the zone, so there is no
analytics snippet in the code. The `pages.dev` preview has no analytics.

## Brand

Wordmark and favicon come from the BeFeast identity kit (`public/brand/`, `public/favicon*`).
Archivo is self-hosted as a variable WOFF2 (`public/fonts/`, SIL OFL 1.1). `scripts/build-og.sh
<dir-with-Archivo-var.ttf>` regenerates `public/og.png`.
