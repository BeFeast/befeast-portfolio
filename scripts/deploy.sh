#!/usr/bin/env bash
# Deploys dist/ to the Cloudflare Pages project via wrangler direct upload.
#
#   scripts/deploy.sh                 build, ensure project exists, upload to production (main)
#   scripts/deploy.sh --attach-domain attach the custom domain and upsert the proxied CNAME
#                                     (only run this after the pages.dev preview has been approved)
#
# Credentials: expects CLOUDFLARE_EMAIL + CLOUDFLARE_API_KEY (Global API Key) in the environment.
# On the studio host `eval "$(cf-env)"` provides them; the script calls it when present.
# Set CLOUDFLARE_ACCOUNT_ID for the account that owns the Pages project.
set -euo pipefail
cd "$(dirname "$0")/.."

PROJECT="${PAGES_PROJECT:-befeast-portfolio}"
ZONE_NAME="befeast.com"
FQDN="portfolio.befeast.com"
WRANGLER="wrangler@4.134.0"

: "${CLOUDFLARE_ACCOUNT_ID:?CLOUDFLARE_ACCOUNT_ID missing}"

if [ -z "${CLOUDFLARE_API_KEY:-}" ] && command -v cf-env >/dev/null 2>&1; then
  eval "$(cf-env)"
fi
: "${CLOUDFLARE_EMAIL:?CLOUDFLARE_EMAIL missing}"
: "${CLOUDFLARE_API_KEY:?CLOUDFLARE_API_KEY missing}"
# The Global Key must win; a token in the environment makes wrangler ignore it.
unset CLOUDFLARE_API_TOKEN CF_API_TOKEN
export CLOUDFLARE_ACCOUNT_ID CLOUDFLARE_EMAIL CLOUDFLARE_API_KEY

API="https://api.cloudflare.com/client/v4"
cf() { curl -sS -H "X-Auth-Email: $CLOUDFLARE_EMAIL" -H "X-Auth-Key: $CLOUDFLARE_API_KEY" -H "Content-Type: application/json" "$@"; }

project_subdomain() {
  cf "$API/accounts/$CLOUDFLARE_ACCOUNT_ID/pages/projects/$PROJECT" | jq -r '.result.subdomain // empty'
}

if [ "${1:-}" = "--attach-domain" ]; then
  sub=$(project_subdomain)
  [ -n "$sub" ] || { echo "project $PROJECT not found; deploy first" >&2; exit 1; }
  echo "Pages subdomain: $sub"
  res=$(cf -X POST "$API/accounts/$CLOUDFLARE_ACCOUNT_ID/pages/projects/$PROJECT/domains" --data "{\"name\":\"$FQDN\"}")
  if [ "$(jq -r .success <<<"$res")" != "true" ] && ! grep -q 'already' <<<"$res"; then echo "$res" >&2; exit 1; fi
  zone=$(cf "$API/zones?name=$ZONE_NAME" | jq -r '.result[0].id')
  rec=$(cf "$API/zones/$zone/dns_records?name=$FQDN&type=CNAME")
  rid=$(jq -r '.result[0].id // empty' <<<"$rec")
  body="{\"type\":\"CNAME\",\"name\":\"${FQDN%%.*}\",\"content\":\"$sub\",\"proxied\":true,\"ttl\":1}"
  if [ -z "$rid" ]; then
    cf -X POST "$API/zones/$zone/dns_records" --data "$body" | jq -r '"CNAME created: " + .result.name + " -> " + .result.content'
  else
    cf -X PATCH "$API/zones/$zone/dns_records/$rid" --data "$body" | jq -r '"CNAME updated: " + .result.name + " -> " + .result.content'
  fi
  echo "Done. Check: curl -sI https://$FQDN"
  exit 0
fi

test -z "$(git status --porcelain)" || echo "warning: working tree not clean" >&2
npm run build
scripts/check-dist.sh

if [ -z "$(project_subdomain)" ]; then
  echo "Creating Pages project $PROJECT"
  cf -X POST "$API/accounts/$CLOUDFLARE_ACCOUNT_ID/pages/projects" --data "{\"name\":\"$PROJECT\",\"production_branch\":\"main\"}" | jq -r '.success, (.errors // [] | .[]?.message)'
fi

npx --yes "$WRANGLER" pages deploy dist --project-name "$PROJECT" --branch main --commit-hash "$(git rev-parse HEAD)" --commit-dirty=true
echo
echo "Production URL: https://$(project_subdomain)"
