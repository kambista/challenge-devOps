#!/usr/bin/env bash
# Pruebas sin clúster. Ejecutar tras instalar dependencias con npm ci.
set -euo pipefail
cd "$(dirname "$0")/.."
npm test
npm run lint
shellcheck scripts/*.sh gcp/*.sh
if scripts/render.sh staging reports-api reports-api:v1; then exit 1; fi
if scripts/render.sh qa reports-api reports-api:invalid; then exit 1; fi
if REPORTS_BUCKET='mal"bucket' scripts/render.sh qa reports-api reports-api:v1; then exit 1; fi
for target in qa production; do
  scripts/render.sh "$target" reports-api reports-api:v1
  f=".artifacts/$target/reports-api/rendered.yaml"
  grep -q "namespace: reports-$target" "$f"
  grep -q "APP_ENV: $target" "$f"
  grep -q 'image: mongo:8.0.40' "$f"
done
REPORTS_BUCKET=demo-reports scripts/render.sh qa reports-api us-central1-docker.pkg.dev/demo/reports/reports-api:v1
grep -q 'REPORTS_BUCKET: demo-reports' .artifacts/qa/reports-api/rendered.yaml
echo 'Validaciones locales completadas'
