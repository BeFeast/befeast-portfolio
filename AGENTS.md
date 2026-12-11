# AGENTS.md — befeast-portfolio

Public studio showcase for BeFeast at portfolio.befeast.com. Code facts for agents; process, approvals and delivery live in the maintainer’s project notes.

## Purpose and layout

- Astro 7, `output: 'static'`, one page (`src/pages/index.astro`) plus `404` and the OK Labs Mesh pages. No client JS, no UI framework, no Tailwind. Styles are plain CSS in `src/styles/global.css` and scoped `<style>` blocks.
- Products are data: `src/content/products/*.yaml`, schema in `src/content.config.ts`. Adding a product means adding one YAML file (and optionally one PNG in `src/assets/screens/`).
- Visual family: pomoi cabinet look with the BeFeast palette. Tokens: paper `#F6F9FF`, navy `#163065`, cobalt `#2563EB`, sky `#38BDF8`, ink `#182B4E`, muted `#73809A`, line `#DCE4F1`. White cards, 1px hairlines, radii 4–8px, no gradients, shadows only on hover. Archivo only.
- Branding: the `beFeast` wordmark from `public/brand/` and the `bF` favicon. Do not draw a new mark, do not use the monogram large, do not add the tile avatar.
- Page order: Header → Hero → Stats → Products (featured, alternating rows with screenshot) → How we build (Launch + 5-step pipeline) → More from the studio (compact cards) → Client work (only if a client entry is enabled) → About → Contact → Footer.
- `scripts/`: `check-dist.sh`, `check-links.sh`, `contact-sheet.py`, `build-og.sh`, `deploy.sh`.

## Commands

| Step | Command | Where | Time |
|---|---|---|---|
| Setup | `npm ci` | checkout (Node ≥ 22.12) | 9 s (measured 21.11.2026) |
| Build | `npm run build` (must pass) | checkout | 5 s (measured 21.11.2026) |
| Dist check | `npm run check:dist` (must print `OK: no internal hosts, no <script>`) | checkout | under 1 s (measured 21.11.2026) |
| Link check | `npm run check:links` (every external link should be 200) | checkout, needs internet | not measured |
| Screenshot review | `scripts/contact-sheet.py <out.html>` | checkout | not measured |
| Dev server | `npm run dev` | checkout | — |
| Deploy | `scripts/deploy.sh` (Cloudflare Pages; credentials from the environment) | operator only | not measured |

## Merge gate

- Forgejo CI builds the site and runs `npm run check:dist`. Check public links when a PR changes their destinations.
- Merging does not deploy; a deploy is a separate operator step.
- One async review by another model family only for changes to `scripts/deploy.sh` or credential handling.

## Hard rules

1. **No internal hosts, ever.** Exclude private network addresses and internal hostnames from tracked files and from `dist/`. The only `*.oklabs.uk` hosts allowed are `sonereli.oklabs.uk`, `karaoke.oklabs.uk` (its old address) and `scribe.oklabs.uk` (public through Cloudflare). `scripts/check-dist.sh` enforces this.
2. **Public links only.** `url:` must be a public product site; `source:` must be a public `github.com/BeFeast/...` repo that returns 200. Verify before adding.
3. **Screenshots** must not show e-mail addresses, spend, IP addresses, device names, internal host names or personal content. Blur or crop before committing. Keep files under ~1600px wide.
4. **Client work** stays `enabled: false` until the client has agreed to be listed.
5. **Stats strip** only shows values that do not age (product count is computed from the collection). No PR counts, no "last 7 days" numbers.
6. **Copy**: English, studio voice ("we"), short. Sonereli copy must not promise processing time or perfect transcription.
7. Custom-domain changes (`scripts/deploy.sh --attach-domain`) only after the `pages.dev` preview has been approved by the studio owner. Never touch other Pages projects or other DNS records.

Deploy facts: Cloudflare Pages project `befeast-portfolio`, production branch `main`, wrangler direct upload. The real Pages subdomain may carry a random suffix; the deploy script reads it from the API and uses it as the CNAME target. Cloudflare Web Analytics is injected at the edge on the custom domain: do not add a beacon.

## Public-repo hygiene

No secrets, tokens or credential paths in the repo, commits or PRs; the deploy script reads credentials from the environment only. No internal hosts (rule 1) and no personal paths.
