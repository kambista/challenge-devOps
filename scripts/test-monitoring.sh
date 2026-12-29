#!/usr/bin/env bash
# Solo en el laboratorio. La política se aplica al cliente, nunca al Service.
set -euo pipefail
k=(kubectl --context kind-kambista -n reports-monitoring)
"${k[@]}" rollout status deployment/observer --timeout=120s
query() {
  "${k[@]}" exec deploy/observer -c prometheus -- \
    promtool query instant http://127.0.0.1:9090 "$1"
}
wait_for() {
  local result
  for _ in {1..15}; do
    result=$(query "$1")
    if [[ $result == *" => 1 @"* ]]; then
      echo "$result"
      return
    fi
    sleep 3
  done
  echo "Tiempo agotado para $1" >&2
  return 1
}
healthy='(probe_success{job="reports-ready"} == 1) and (up{job="reports-ready"} == 1) unless on() ALERTS{alertname="ReportsNotReady"}'
wait_for "$healthy"
policy="simulate-outage-$$"
restore() {
  "${k[@]}" delete networkpolicy "$policy" --ignore-not-found
}
# El DNS sigue operativo y el scrape por loopback permanece disponible.
"${k[@]}" create -f - <<YAML
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: $policy
spec:
  podSelector:
    matchLabels:
      app: observer
  policyTypes: [Egress]
  egress:
    - ports:
        - {protocol: UDP, port: 53}
        - {protocol: TCP, port: 53}
YAML
trap restore EXIT
trap 'exit 1' INT TERM
wait_for 'ALERTS{alertname="ReportsNotReady",alertstate="firing"} and on(job,instance) (up{job="reports-ready"} == 1)'
query 'probe_success{job="reports-ready"}'
restore
trap - EXIT INT TERM
wait_for "$healthy"
echo "Recuperación verificada. ReportsNotReady resuelta."
