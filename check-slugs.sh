#!/bin/bash
# Pre-push guard for the demos hub.
# Run from the repo root before pushing: ./check-slugs.sh
# Fails if two hub cards share a slug (a collision would overwrite a live demo),
# if a card points at a slug with no page, or if a page has no card.
set -u
fail=0
hrefs=$(grep -o 'class="c" href="[^"]*"' index.html | sed 's/.*href="//;s/"$//')
dupes=$(printf '%s\n' "$hrefs" | sort | uniq -d)
if [ -n "$dupes" ]; then
  echo "DUPLICATE CARD SLUGS (would overwrite a live demo):"
  printf '%s\n' "$dupes"
  fail=1
fi
for h in $(printf '%s\n' "$hrefs" | sort -u); do
  case "$h" in
    http*|mailto:*|tel:*) echo "WARN: card points outside the repo: $h"; continue ;;
  esac
  d=${h%/}
  if [ ! -f "$d/index.html" ]; then echo "CARD WITHOUT PAGE: $h"; fail=1; fi
done
for d in */; do
  d=${d%/}
  case "$d" in previews|.git) continue ;; esac
  if [ ! -f "$d/index.html" ]; then echo "PAGE WITHOUT CARD: $d"; fail=1; fi
done
if [ $fail -eq 0 ]; then
  echo "slug check: OK ($(printf '%s\n' "$hrefs" | wc -l) cards, all slugs unique, all backed by a page)"
fi
exit $fail
