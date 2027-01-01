#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_ID="${PROJECT_ID:-kambista-challenge-devops}"
CLUSTER_NAME="${CLUSTER_NAME:-kambista-devops}"
CLUSTER_ZONE="${CLUSTER_ZONE:-us-central1-a}"

for command in gcloud kubectl; do
  if ! command -v "${command}" >/dev/null 2>&1; then
    echo "Error: ${command} no está instalado o no está en PATH." >&2
    exit 1
  fi
done

cluster_exists=true
if ! gcloud container clusters describe "${CLUSTER_NAME}" \
  --zone "${CLUSTER_ZONE}" \
  --project "${PROJECT_ID}" >/dev/null 2>&1; then
  cluster_exists=false
  echo "El clúster ${CLUSTER_NAME} no existe en ${PROJECT_ID}/${CLUSTER_ZONE}."
fi

if [[ "${cluster_exists}" == true ]]; then
  echo "Eliminando workloads para liberar LoadBalancers y discos persistentes..."
  gcloud container clusters get-credentials "${CLUSTER_NAME}" \
    --zone "${CLUSTER_ZONE}" \
    --project "${PROJECT_ID}"

  for namespace in kambista datadog; do
    if kubectl get namespace "${namespace}" >/dev/null 2>&1; then
      kubectl delete namespace "${namespace}" --wait=true --timeout=10m
    fi
  done

  echo "Eliminando el clúster ${CLUSTER_NAME}..."
  gcloud container clusters delete "${CLUSTER_NAME}" \
    --zone "${CLUSTER_ZONE}" \
    --project "${PROJECT_ID}" \
    --quiet
fi

echo "Verificando recursos de cómputo restantes..."
gcloud compute forwarding-rules list \
  --project "${PROJECT_ID}" \
  --format="table(name,region,IPAddress,status)"
gcloud compute disks list \
  --project "${PROJECT_ID}" \
  --format="table(name,zone,sizeGb,status)"
gcloud compute addresses list \
  --project "${PROJECT_ID}" \
  --format="table(name,region,address,status)"

echo "Teardown finalizado. Artifact Registry, Cloud Storage e IAM se conservaron."
