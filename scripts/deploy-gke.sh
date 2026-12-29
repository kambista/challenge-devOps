#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
project=${1:?proyecto}
region=${2:?region}
bucket=${3:?bucket}
tag=${4:?version}
scripts/validate.sh qa reports-api "$tag"
context="gke_${project}_${region}_reports"
[[ $(kubectl config current-context) == "$context" ]] || { echo "Se esperaba $context" >&2; exit 1; }
image="$region-docker.pkg.dev/$project/reports/reports-api"
digest=$(gcloud artifacts docker images describe "$image:$tag" --project="$project" --format='value(image_summary.digest)')
scripts/render-gke.sh "$image@$digest" "$bucket"
k=(kubectl --context "$context" -n reports-gke)
kubectl create namespace reports-gke --dry-run=client -o yaml | kubectl --context "$context" apply -f -
"${k[@]}" apply --dry-run=server --validate=strict -f .artifacts/gke.yaml
"${k[@]}" apply -f .artifacts/gke.yaml
"${k[@]}" rollout status statefulset/mongodb --timeout=600s
"${k[@]}" rollout status deployment/reports-api --timeout=600s
"${k[@]}" get pods,svc,pvc
