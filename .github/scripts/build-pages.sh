#!/usr/bin/env bash
set -euo pipefail
export NEXT_TELEMETRY_DISABLED=1
root="$(pwd)"
profile="$(cat .pages-profile)"
out="$root/.pages-output"
[[ ! -e "$out" ]] || { echo 'Build output already exists'; exit 1; }
mkdir "$out"
copy_public() { cp -a -- "$@" "$out/"; }
case "$profile" in
  both-innovations-staging)
    npm ci
    npm test
    npm run seo:audit
    copy_public *.html *.png *.ico *.xml robots.txt site.webmanifest assets about blog contact demo founder media media-kit press products
    ;;
  simple-reminder-staging|arun-both-innovations-staging)
    copy_public *.html robots.txt sitemap.xml
    [[ ! -d assets ]] || copy_public assets
    [[ ! -f _redirects ]] || copy_public _redirects
    ;;
  trendy-haven-staging|aura-playground-staging|csc-centre-staging|eyes-staging)
    npm ci
    npm run build
    cp -a out/. "$out/"
    if [[ "$profile" == csc-centre-staging ]]; then copy_public public/robots.txt public/sitemap*.xml; fi
    if [[ "$profile" == aura-playground-staging ]]; then
      mkdir -p "$out/api"
      printf '%s' '{"name":"John Doe"}' > "$out/api/hello"
    fi
    ;;
  *) echo "Unknown staging profile"; exit 1;;
esac
find "$out" -type f -name .gitkeep -delete
printf '/*\n  X-Robots-Tag: noindex, nofollow\n' > "$out/_headers"
if [[ "$profile" == aura-playground-staging ]]; then
  printf '\n/api/hello\n  Content-Type: application/json; charset=utf-8\n' >> "$out/_headers"
fi
test -s "$out/index.html"
