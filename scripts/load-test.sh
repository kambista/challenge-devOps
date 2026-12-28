#!/usr/bin/env bash
# Mide si dos rollouts seguidos cortan peticiones que pasan por el Service. Dura 100 s:
# si metrics-server está instalado (scripts/monitoring.sh), el HPA sube a 4 réplicas
# y los dos rollouts deben caber dentro.
set -euo pipefail
ns=${1:-reports-qa}
service=${2:-reports-api}
k=(kubectl -n "$ns")
image=$("${k[@]}" get deploy "$service" -o jsonpath='{.spec.template.spec.containers[0].image}')
trap '"${k[@]}" delete pod load-test --ignore-not-found >/dev/null' EXIT
"${k[@]}" run load-test --image="$image" --image-pull-policy=IfNotPresent --restart=Never --command -- node -e "
const count={}, end=Date.now()+100000;
async function worker(){
  while(Date.now()<end){
    let result;
    try{ result=(await fetch('http://$service/ready',{headers:{connection:'close'},signal:AbortSignal.timeout(5000)})).status; }
    catch(e){ result=e.cause?.code||e.name; }
    count[result]=(count[result]||0)+1;
    await new Promise(r=>setTimeout(r,5));
  }
}
Promise.all(Array.from({length:10},worker)).then(()=>console.log(JSON.stringify(count)));"
"${k[@]}" wait --for=condition=Ready pod/load-test --timeout=30s
for _ in 1 2; do
  "${k[@]}" rollout restart "deployment/$service"
  "${k[@]}" rollout status "deployment/$service" --timeout=120s
done
# Si la carga acabó antes que los rollouts, la medición no los cubre y no es válida.
[[ $("${k[@]}" get pod load-test -o jsonpath='{.status.phase}') == Running ]] || { echo 'La carga terminó antes que los rollouts' >&2; exit 1; }
# logs -f espera a que termine el pod. Solo se acepta que todas las respuestas sean 200.
result=$("${k[@]}" logs -f load-test)
echo "$result"
[[ $result =~ ^\{\"200\":[0-9]+\}$ ]]
