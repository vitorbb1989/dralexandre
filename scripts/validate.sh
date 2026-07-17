#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

fail=0
err() { echo "FALHA: $1" >&2; fail=1; }
ok() { echo "OK: $1"; }

# 1. Arquivos obrigatórios
required_files=(
  index.html
  styles.css
  script.js
  politica-de-privacidade.html
  termos-de-uso.html
  robots.txt
  sitemap.xml
  favicon.svg
  vercel.json
  Dockerfile
  nginx.conf
  security-headers.conf
  docker-stack.yml
  assets/logo.svg
  assets/dr-alexandre-hero.webp
  assets/dr-alexandre-institucional.webp
  assets/dr-alexandre-og.webp
)
for f in "${required_files[@]}"; do
  if [ -f "$f" ]; then ok "arquivo presente: $f"; else err "arquivo ausente: $f"; fi
done

site_files=(
  index.html styles.css script.js politica-de-privacidade.html termos-de-uso.html
  robots.txt sitemap.xml favicon.svg vercel.json README.md
)

# 2. Grafias incorretas de Jaquellyne (apenas nos arquivos publicados do site)
if grep -nHiE "\bjaqueline\b|\bjacqueline\b|\bjaquelynne\b|\bjaquellyn\b|alexandreejaqueline" "${site_files[@]}"; then
  err "grafia incorreta de Jaquellyne encontrada"
else
  ok "nenhuma grafia incorreta de Jaquellyne"
fi

# 3. URLs antigas / incorretas (apenas nos arquivos publicados do site)
if grep -nHiE "dralexandresaboia\.com\.br|alexandreejaqueline\.com\.br|medicinapreventiva\.alexandreejaqueline\.com\.br" "${site_files[@]}"; then
  err "URL antiga/incorreta encontrada"
else
  ok "nenhuma URL antiga encontrada"
fi

# 4. Domínio de produção presente nos pontos obrigatórios
for f in index.html politica-de-privacidade.html termos-de-uso.html robots.txt sitemap.xml; do
  if grep -q "medicinapreventiva.alexandreejaquellyne.com.br" "$f"; then
    ok "domínio de produção presente em $f"
  else
    err "domínio de produção ausente em $f"
  fi
done

# 5. Placeholders / lorem ipsum
if grep -RniE "lorem ipsum|\bTODO\b|\bFIXME\b|xxx-xxx-xxxx|placeholder" --exclude-dir=.git --exclude-dir=scripts . ; then
  err "placeholder ou lorem ipsum encontrado"
else
  ok "nenhum placeholder encontrado"
fi

# 6. JavaScript inline incompatível com CSP (tag <script> sem src e sem type=application/ld+json)
inline_script_hits=$(grep -n '<script' index.html politica-de-privacidade.html termos-de-uso.html 2>/dev/null \
  | grep -v 'src=' \
  | grep -v 'application/ld+json' || true)
if [ -n "$inline_script_hits" ]; then
  echo "$inline_script_hits"
  err "script inline potencialmente incompatível com CSP"
else
  ok "nenhum script inline incompatível com CSP"
fi

# 7. JSON-LD válido (checagem estrutural simples com python se disponível)
if command -v python3 >/dev/null 2>&1; then
  python3 - <<'PYEOF' || fail=1
import re, json, sys
html = open("index.html", encoding="utf-8").read()
m = re.search(r'<script type="application/ld\+json">(.*?)</script>', html, re.S)
if not m:
    print("FALHA: bloco JSON-LD não encontrado")
    sys.exit(1)
try:
    json.loads(m.group(1))
    print("OK: JSON-LD válido")
except Exception as e:
    print(f"FALHA: JSON-LD inválido: {e}")
    sys.exit(1)
PYEOF
else
  echo "AVISO: python3 não encontrado, pulando validação estrutural do JSON-LD"
fi

# 8. vercel.json válido
if command -v python3 >/dev/null 2>&1; then
  python3 -c "import json; json.load(open('vercel.json'))" && ok "vercel.json válido" || err "vercel.json inválido"
fi

# 9. sitemap.xml válido
if command -v python3 >/dev/null 2>&1; then
  python3 -c "import xml.etree.ElementTree as ET; ET.parse('sitemap.xml')" && ok "sitemap.xml válido" || err "sitemap.xml inválido"
fi

# 9b. SVGs são XML bem formado (ex.: & sem escapar quebra a renderização como imagem)
if command -v python3 >/dev/null 2>&1; then
  for svg in favicon.svg assets/logo.svg; do
    python3 -c "import xml.etree.ElementTree as ET; ET.parse('$svg')" \
      && ok "$svg é XML válido" \
      || err "$svg não é XML válido (ex.: '&' sem ser '&amp;' quebra a imagem no navegador)"
  done
fi

# 10. robots.txt aponta para o sitemap correto
if grep -q "^Sitemap: https://medicinapreventiva.alexandreejaquellyne.com.br/sitemap.xml$" robots.txt; then
  ok "robots.txt aponta para o sitemap correto"
else
  err "robots.txt não aponta para o sitemap correto"
fi

# 11. Links locais quebrados (href/src relativos apontando para arquivos inexistentes)
broken_links_file="$(mktemp)"
trap 'rm -f "$broken_links_file"' EXIT
for f in index.html politica-de-privacidade.html termos-de-uso.html; do
  refs=$(grep -oE '(href|src)="[^"#][^"]*"' "$f" | sed -E 's/^(href|src)="//; s/"$//')
  while IFS= read -r ref; do
    [ -z "$ref" ] && continue
    case "$ref" in
      http*|mailto:*|tel:*) continue ;;
    esac
    target="${ref%%#*}"
    [ -z "$target" ] && continue
    if [ ! -f "$target" ]; then
      echo "link local quebrado em $f -> $target" >> "$broken_links_file"
    fi
  done <<< "$refs"
done
if [ -s "$broken_links_file" ]; then
  cat "$broken_links_file"
  err "links locais quebrados encontrados"
else
  ok "nenhum link local quebrado"
fi

if [ "$fail" -ne 0 ]; then
  echo "VALIDAÇÃO FALHOU"
  exit 1
fi

echo "VALIDAÇÃO OK"
