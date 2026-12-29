#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
project=${1:?proyecto}
region=${2:?region}
bucket=${3:?bucket esperado}
context="gke_${project}_${region}_reports"
k=(kubectl --context "$context" -n reports-gke)
mkdir -p .artifacts
"${k[@]}" port-forward --address 127.0.0.1 svc/reports-api :80 >.artifacts/gke-port.log 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for _ in {1..30}; do
  kill -0 "$pid" || { cat .artifacts/gke-port.log; exit 1; }
  port=$(sed -n 's/^Forwarding from 127.0.0.1:\([0-9]*\) .*/\1/p' .artifacts/gke-port.log)
  [[ -n $port ]] && break
  sleep 1
done
[[ $port =~ ^[0-9]+$ ]]
url=http://127.0.0.1:$port
curl -fsS --max-time 15 "$url/health" | jq -e '.status == "ok"'
curl -fsS --max-time 15 "$url/ready" | jq -e '.status == "ready"'
code=$(curl -sS --max-time 90 -o .artifacts/gke-report.json -w '%{http_code}' \
  -H 'Content-Type: application/json' -d '{"title":"GKE smoke","description":"QA"}' "$url/reports")
[[ $code == 201 ]] || { echo "POST /reports HTTP $code" >&2; exit 1; }
id=$(jq -er '.id | select(test("^[0-9a-f-]{36}$"))' .artifacts/gke-report.json)
uri="gs://$bucket/$id.json"
jq -e --arg uri "$uri" '.environment == "qa" and .location == $uri' .artifacts/gke-report.json
# El operador verifica el contenido con sus permisos de lectura.
gcloud storage cat "$uri" --project="$project" > .artifacts/gke-object.json
jq -e -s 'length == 2 and (.[0] | del(.location)) == .[1]' .artifacts/gke-report.json .artifacts/gke-object.json
"${k[@]}" exec mongodb-0 -- mongosh reports --quiet --eval \
  "db.reports.findOne({id: '$id'}, {_id:0})" --json=relaxed > .artifacts/gke-mongo.json
jq -e -s 'length == 2 and .[0] == .[1]' .artifacts/gke-report.json .artifacts/gke-mongo.json
echo "POST 201, objeto y documento verificados para $id"
