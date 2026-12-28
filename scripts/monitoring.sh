#!/usr/bin/env bash
# Instala metrics-server, Prometheus y Grafana en kind y comprueba que miden la API de un ambiente.
set -euo pipefail
cd "$(dirname "$0")/.."
ns=${1:-reports-qa}
[[ $(kubectl config current-context) == "kind-${CLUSTER:-kambista}" ]] || { echo 'Contexto kind incorrecto' >&2; exit 1; }
kubectl apply -k monitoring/metrics-server
kubectl apply -k monitoring
kubectl -n kube-system rollout status deployment/metrics-server --timeout=180s
for name in blackbox kube-state-metrics prometheus grafana; do
  kubectl -n monitoring rollout status "deployment/$name" --timeout=180s
done
# Cada consulta debe devolver datos: un objetivo sin medir también es un fallo.
check() {
  local result=
  for _ in {1..30}; do
    result=$(kubectl -n monitoring exec deployment/prometheus -- promtool query instant http://localhost:9090 "$1" 2>&1) || true
    if [[ $result == *'=> '* ]]; then echo "OK  $1"; return; fi
    sleep 3
  done
  echo "Sin datos: $1" >&2; echo "$result" >&2; return 1
}
check "probe_success{namespace=\"$ns\"} == 1"
check "kube_deployment_status_replicas_available{namespace=\"$ns\",deployment!=\"mongodb\"} >= 2"
check "rate(container_cpu_usage_seconds_total{namespace=\"$ns\",container!=\"\"}[1m])"
kubectl -n "$ns" wait --for=condition=ScalingActive hpa --all --timeout=90s
kubectl -n "$ns" get hpa
