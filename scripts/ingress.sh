#!/usr/bin/env bash
set -euo pipefail
target=${1:?qa o production}
case "$target" in qa|production) ;; *) exit 2 ;; esac
k=(kubectl --context "kind-${CLUSTER:-kambista}" -n "reports-$target")
"${k[@]}" rollout status deployment/reports-router --timeout=180s
"${k[@]}" port-forward deployment/reports-router --address 127.0.0.1 18088:8000 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
url=http://127.0.0.1:18088/ready
for _ in {1..30}; do
  sleep 1
  kill -0 "$pid"
  if curl -fs --max-time 4 -H "Host: reports-$target.test" "$url" | jq -e '.status == "ready"' >/dev/null; then
    [[ $(curl -sS --max-time 4 -H "Host: invalid.test" -o /dev/null -w '%{http_code}' "$url") == 404 ]]
    echo "Ingress reports-$target.test /ready OK. Host desconocido 404"
    exit 0
  fi
done
echo "El Ingress no responde" >&2
exit 1
