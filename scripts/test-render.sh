#!/usr/bin/env bash
# Contrato del workflow sin Docker, registro ni clúster.
set -euo pipefail
cd "$(dirname "$0")/.."
reject() {
  if scripts/validate.sh "$@" 2>/dev/null; then
    echo "El validador aceptó una entrada inválida" >&2
    exit 1
  fi
}
reject staging reports-api v1
reject qa mongodb v1
reject qa reports-router v1
reject qa wait-for-mongo v1
reject qa ../app v1
reject production reports-api latest
reject production reports-api v0
for target in qa production; do
  scripts/render.sh "$target" sample-api ghcr.io/example/sample-api:v12
  file=.artifacts/rendered.yaml
  grep -Fq "APP_ENV: $target" "$file"
  grep -Fq "namespace: reports-$target" "$file"
  grep -Fq "host: reports-$target.test" "$file"
  grep -Fq 'app: sample-api' "$file"
  [[ $(grep -Fc 'image: ghcr.io/example/sample-api:v12' "$file") == 2 ]]
  if grep -Eq 'reports-local|reports-api|devops-test' "$file"; then
    echo "Restos del entorno local en $file" >&2
    exit 1
  fi
  echo "Render $target verificado"
done
