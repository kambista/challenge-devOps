#!/usr/bin/env bash
set -Eeuo pipefail

NAMESPACE="${1:-kambista}"
DEPLOYMENT="${2:-reports-api}"
SERVICE="${3:-reports-api}"
LOCAL_PORT="${4:-3000}"
SERVICE_PORT="${5:-3000}"
LOG_FILE="${TMPDIR:-/tmp}/reports-api-port-forward.log"

if ! command -v kubectl >/dev/null 2>&1; then
  echo "Error: kubectl no está instalado o no está en PATH." >&2
  exit 1
fi

cleanup() {
  if [[ -n "${PORT_FORWARD_PID:-}" ]] && kill -0 "${PORT_FORWARD_PID}" 2>/dev/null; then
    kill "${PORT_FORWARD_PID}" || true
    wait "${PORT_FORWARD_PID}" 2>/dev/null || true
  fi
}
trap cleanup EXIT

echo "Esperando rollout de ${DEPLOYMENT} en ${NAMESPACE}..."
kubectl rollout status "deployment/${DEPLOYMENT}" \
  --namespace "${NAMESPACE}" \
  --timeout 120s

kubectl get pods \
  --namespace "${NAMESPACE}" \
  --selector "app=${DEPLOYMENT}"

echo "Iniciando port-forward localhost:${LOCAL_PORT} -> ${SERVICE}:${SERVICE_PORT}..."
kubectl port-forward \
  --namespace "${NAMESPACE}" \
  "service/${SERVICE}" \
  "${LOCAL_PORT}:${SERVICE_PORT}" >"${LOG_FILE}" 2>&1 &
PORT_FORWARD_PID=$!

for attempt in {1..30}; do
  if curl --fail --silent "http://127.0.0.1:${LOCAL_PORT}/health" >/dev/null; then
    break
  fi

  if [[ "${attempt}" -eq 30 ]]; then
    echo "Error: la API no respondió a /health." >&2
    cat "${LOG_FILE}" >&2
    exit 1
  fi

  sleep 2
done

curl --fail --silent --show-error "http://127.0.0.1:${LOCAL_PORT}/health"
echo
curl --fail --silent --show-error "http://127.0.0.1:${LOCAL_PORT}/ready"
echo
echo "Despliegue verificado correctamente."
