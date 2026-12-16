#!/usr/bin/env bash
# Проверки хаба agi2027.github.io: noindex (DEMO), без ДЕМО-ярлыков (D50), CTA, CSP, локальные шрифты, ссылки на магазины.
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
err() { echo "FAIL: $*"; fail=1; }
for f in index.html 404.html robots.txt sitemap.xml assets/hub.css d59400f38c5c8469f15e1e8a24ed37e7.txt \
         assets/fonts/OFL-Manrope.txt assets/fonts/OFL-Fraunces.txt; do [ -e "$f" ] || err "MISSING: $f"; done
for f in index.html 404.html; do
  grep -q '<meta name="robots" content="noindex, nofollow">' "$f" || err "NO noindex: $f"
  grep -q '<meta http-equiv="Content-Security-Policy" content="default-src '"'"'self'"'"';' "$f" || err "NO CSP: $f"
  if sed -e '1,/<\/head>/d' "$f" | sed -e 's/<[^>]*>/ /g' | grep -Eq 'ДЕМО|DEMO|[Дд]емо|[Dd]emo version'; then err "DEMO TEXT: $f"; fi
  grep -q '<title>[^<]*\([Дд]емо\|ДЕМО\|DEMO\)' "$f" && err "DEMO IN TITLE: $f"
  grep -q '>Оставить заявку<' "$f" || err "NO «Оставить заявку»: $f"
  grep -q 'href="https://t.me/ruusa_bot?start=site_ruusa_lead">Написать менеджеру<' "$f" || err "NO «Написать менеджеру»: $f"
  grep -q 'data-sticky-cta' "$f" || err "NO STICKY CTA: $f"
  grep -q 'legal.html' "$f" || err "NO «Информация для клиентов»: $f"
  grep -Eq '<script|<style| style="| on[a-z]+="' "$f" && err "INLINE SCRIPT/STYLE: $f"
  grep -Eq 'fonts\.googleapis|cdn\.|jsdelivr|unpkg' "$f" && err "CDN: $f"
  # внешние ссылки на сайты — с UTM
  if grep -oE 'href="https://agi2027\.github\.io/(RUUSA-SHOP-V0|BEAUTY-VIBE-SHOP-V0)/[^"]*"' "$f" | grep -v 'utm_source=hub&amp;utm_medium=[a-z0-9_]*&amp;utm_campaign=session1216'; then err "LINK WITHOUT UTM: $f"; fi
done
grep -q 'https://t.me/beautyvibeshopbot?start=site_beauty_lead' index.html || err "NO Beauty Vibe manager link"
for u in https://t.me/ruusashop https://t.me/beautivib 'RUUSA-SHOP-V0/' 'BEAUTY-VIBE-SHOP-V0/' 'id="how"' 'id="contacts"'; do grep -q "$u" index.html || err "index.html lacks $u"; done
grep -q '^Disallow: /$' robots.txt || err "robots.txt lacks Disallow: /"
grep -q '<loc>https://agi2027.github.io/</loc>' sitemap.xml || err "sitemap.xml"
# шрифты — только локальные файлы, на которые ссылается CSS
for w in $(grep -oE 'fonts/[a-z0-9-]+\.woff2' assets/hub.css | sort -u); do [ -f "assets/$w" ] || err "MISSING FONT assets/$w"; done
grep -q '"Fraunces"' assets/hub.css && grep -q '"Manrope"' assets/hub.css || err "fonts Fraunces + Manrope"
[ "$fail" = 0 ] && echo "OK: org-site check passed"
exit $fail
