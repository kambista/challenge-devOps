#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
env_name=${1:?qa o production}
service=${2:?servicio}
image=${3:?imagen con versión}
cluster=${CLUSTER:-kambista}
scripts/render.sh "$env_name" "$service" "$image"
# Solo se despliega en el kind de laboratorio o en el clúster de GKE indicado de forma explícita.
context=$(kubectl config current-context)
case "$context" in
  "kind-$cluster") kind load docker-image "$image" --name "$cluster" ;;
  "gke_${GCP_PROJECT_ID:-}_${GCP_REGION:-}_$cluster") ;; # GKE descarga la imagen del registro.
  *) echo "Contexto inesperado: $context" >&2; exit 1 ;;
esac
dir=".artifacts/$env_name/$service"
kubectl apply -f "$dir/namespace.yaml"
kubectl apply --dry-run=server --validate=strict -f "$dir/rendered.yaml"
existing=$(kubectl -n "reports-$env_name" get deployment "$service" --ignore-not-found -o name)
kubectl apply -f "$dir/rendered.yaml"
# El manifiesto no fija réplicas para no pelear con el HPA. Solo al crear el Deployment se parte
# de dos, para no depender de que el HPA ya esté funcionando.
if [[ -z $existing ]]; then kubectl -n "reports-$env_name" scale "deployment/$service" --replicas=2; fi
scripts/verify.sh "reports-$env_name" "$service" "$env_name"
