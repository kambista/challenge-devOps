#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="${1:?Uso: $0 <qa|production> [servicio]}"
SERVICE="${2:-reports-api}"
NAMESPACE="reports-${ENVIRONMENT}"
PORT="${LOCAL_PORT:-8080}"
URL="http://localhost:${PORT}"

echo "==> Esperando el rollout de ${SERVICE} en ${NAMESPACE}"
kubectl rollout status "deployment/${SERVICE}" -n "$NAMESPACE" --timeout=180s

kubectl port-forward -n "$NAMESPACE" "svc/${SERVICE}" "${PORT}:80" >/dev/null &
PF_PID=$!
trap 'kill "$PF_PID" 2>/dev/null || true' EXIT

for endpoint in health ready; do
  echo "==> GET /${endpoint}"
  curl -fsS --retry 10 --retry-delay 1 --retry-connrefused "${URL}/${endpoint}"
  echo
done

echo "==> POST /reports"
response=$(curl -fsS -X POST "${URL}/reports" \
  -H 'Content-Type: application/json' \
  -d '{"title":"smoke test","description":"verificacion automatica"}')
echo "$response"

if [[ "$response" != *"\"environment\":\"${ENVIRONMENT}\""* ]]; then
  echo "ERROR: la API no responde con environment=${ENVIRONMENT}" >&2
  exit 1
fi

echo "==> Despliegue verificado"
