#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
target=${1:?qa o production}
service=${2:-reports-api}
scripts/validate.sh "$target" "$service" v1
k=(kubectl --context "kind-${CLUSTER:-kambista}" -n "reports-$target")
image=$("${k[@]}" get deploy "$service" -o jsonpath='{.spec.template.spec.containers[0].image}')
client="smoke-$$"
# Consultar el estado del pod evita depender del attach de kubectl en CI.
code=$(cat <<'JS'
const assert = require("node:assert/strict");
const [service, env] = process.argv.slice(1);
async function check(path, status, options) {
  const res = await fetch("http://" + service + path, {signal: AbortSignal.timeout(8000), ...options});
  const body = await res.json();
  console.log(path, res.status, body);
  assert.equal(res.status, status);
  return body;
}
(async () => {
  assert.equal((await check("/health", 200)).status, "ok");
  assert.equal((await check("/ready", 200)).status, "ready");
  const report = await check("/reports", 201, {
    method: "POST", headers: {"Content-Type": "application/json"},
    body: JSON.stringify({title: "Prueba de despliegue", description: env})
  });
  assert.equal(report.environment, env);
  assert.ok(report.id && report.location.endsWith("/" + report.id + ".json"));
  // El cliente llega a la API, pero no debe abrir una sesión TCP directa a MongoDB.
  const {address} = await require("node:dns/promises").lookup("mongodb", {family:4});
  await new Promise((resolve,reject) => {
    const tcp = require("node:net").connect(27017, address);
    tcp.once("connect", () => { tcp.destroy(); reject(Error("MongoDB permite al cliente externo")); });
    tcp.once("error", reject);
    tcp.setTimeout(4000, () => { tcp.destroy(); resolve(); });
  });
  console.log("NetworkPolicy: MongoDB aislado del cliente");
})().catch(err => { console.error(err); process.exitCode = 1; });
JS
)
"${k[@]}" run "$client" --image="$image" --image-pull-policy=Never --restart=Never \
  --command -- node -e "$code" -- "$service" "$target"
trap '"${k[@]}" delete pod "$client" --ignore-not-found --wait=false >/dev/null' EXIT
for _ in {1..60}; do
  phase=$("${k[@]}" get pod "$client" -o jsonpath='{.status.phase}')
  case "$phase" in Succeeded|Failed) break ;; esac
  sleep 1
done
"${k[@]}" logs "$client" --pod-running-timeout=10s
[[ $phase == Succeeded ]]
