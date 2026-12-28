#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
env_name=${1:-}
service=${2:-}
image=${3:-}
bucket=${REPORTS_BUCKET:-}
case "$env_name" in qa|production) ;; *) echo "Ambiente inválido: usa qa o production" >&2; exit 2;; esac
[[ $service =~ ^[a-z]([a-z0-9-]{0,47}[a-z0-9])?$ && $service != mongodb ]] || exit 2
[[ $image =~ ^(ghcr\.io/[a-z0-9_.-]+/|[a-z0-9-]+-docker\.pkg\.dev/[a-z0-9-]+/[a-z0-9-]+/)?[a-z0-9_-]+:v[1-9][0-9]*$ ]] || exit 2
[[ -z $bucket || $bucket =~ ^[a-z0-9][a-z0-9._-]{1,61}[a-z0-9]$ ]] || { echo 'REPORTS_BUCKET inválido' >&2; exit 2; }
out="$PWD/.artifacts/$env_name/$service"
mkdir -p "$out"
cp k8s/skaffold.yaml "$out/"
for f in namespace api mongodb network-policy; do
  sed -e "s/reports-qa/reports-$env_name/g" \
      -e "s/APP_ENV: \"qa\"/APP_ENV: \"$env_name\"/" \
      -e "s/reports-api/$service/g" \
      -e "s/REPORTS_BUCKET: \"\"/REPORTS_BUCKET: \"$bucket\"/" \
      -e "s|image: $service:v1|image: $image|" "k8s/$f.yaml" > "$out/$f.yaml"
done
cd "$out"
skaffold render --offline --digest-source=none --output=rendered.yaml
grep -Fq "$image" rendered.yaml
