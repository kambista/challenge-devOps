#!/usr/bin/env bash
set -euo pipefail
ns=${1:?namespace}
service=${2:-reports-api}
env_name=${3:-qa}
# Autopilot puede tener que crear un nodo: el workflow amplía ROLLOUT_TIMEOUT y POD_TIMEOUT (segundos).
k=(kubectl -n "$ns")
# rollout status ya exige réplicas nuevas disponibles e ignora los pods en Terminating.
for name in mongodb "$service"; do
  "${k[@]}" rollout status "deployment/$name" --timeout="${ROLLOUT_TIMEOUT:-240s}"
done
# Debe haber al menos el mínimo de réplicas del HPA, pedidas y listas.
min=$("${k[@]}" get hpa "$service" --ignore-not-found -o jsonpath='{.spec.minReplicas}')
for _ in {1..30}; do
  replicas=$("${k[@]}" get deployment "$service" -o jsonpath='{.spec.replicas}')
  if (( replicas >= ${min:-1} )); then break; fi
  sleep 3
done
(( replicas >= ${min:-1} )) || { echo "El Deployment pide $replicas réplicas y el mínimo es ${min:-1}" >&2; exit 1; }
"${k[@]}" rollout status "deployment/$service" --timeout="${ROLLOUT_TIMEOUT:-240s}"
"${k[@]}" get pods,svc,endpointslices
# Las peticiones salen de un pod cliente. Desde un pod de la API no sirven: en GKE se pierden
# cuando el Service las devuelve al mismo pod que las hizo.
image=$("${k[@]}" get deployment "$service" -o jsonpath='{.spec.template.spec.containers[0].image}')
bucket=$("${k[@]}" get configmap "$service" -o jsonpath='{.data.REPORTS_BUCKET}')
policy=$("${k[@]}" get networkpolicy mongodb --ignore-not-found -o name)
client=$(cat <<'JS'
const net=require('node:net');
const [service,env,bucket,policy]=process.argv.slice(1);
async function request(path, expected, options) {
  const r=await fetch('http://'+service+path,{signal:AbortSignal.timeout(6000),...options});
  console.log(path,r.status);
  if(r.status!==expected) throw Error(await r.text());
  return r.json();
}
const connects=(host,port)=>new Promise(resolve=>{
  const s=net.connect({host,port,timeout:3000});
  const end=(ok)=>{s.destroy();resolve(ok);};
  s.on('connect',()=>end(true)); s.on('timeout',()=>end(false)); s.on('error',()=>end(false));
});
(async()=>{
  // Da tiempo a que el motor de red registre la IP de este pod.
  await new Promise(r=>setTimeout(r,3000));
  await request('/health',200);
  const ready=await request('/ready',200);
  if(ready.status!=='ready') throw Error('Respuesta inesperada');
  const report=await request('/reports',201,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({title:'Smoke test',description:'Verificación de escritura'})});
  if(!report.id || !report.location || report.environment!==env) throw Error(JSON.stringify(report));
  if(bucket && !report.location.startsWith('gs://'+bucket+'/')) throw Error('El reporte no llegó al bucket');
  console.log(report.environment,report.id,report.location);
  // Este pod llega a la API, así que si no llega a MongoDB es por la política de red.
  if(policy) {
    if(await connects('mongodb',27017)) throw Error('Un pod sin permiso llega a MongoDB');
    console.log('MongoDB rechaza a otros pods');
  }
})().catch(e=>{console.error(e);process.exitCode=1});
JS
)
trap '"${k[@]}" delete pod verify --ignore-not-found --now >/dev/null' EXIT
"${k[@]}" delete pod verify --ignore-not-found --now >/dev/null
"${k[@]}" run verify --image="$image" --image-pull-policy=IfNotPresent --restart=Never \
  --command -- node -e "$client" -- "$service" "$env_name" "$bucket" "$policy" >/dev/null
end=$((SECONDS + ${POD_TIMEOUT:-60}))
phase=
until [[ $phase == Succeeded || $phase == Failed ]] || (( SECONDS > end )); do
  sleep 2
  phase=$("${k[@]}" get pod verify -o jsonpath='{.status.phase}')
done
# En un GKE recién creado, kubectl logs puede tardar en estar disponible.
for _ in {1..30}; do
  if "${k[@]}" logs verify; then break; fi
  sleep 5
done
[[ $phase == Succeeded ]] || { echo "La verificación terminó en estado ${phase:-desconocido}" >&2; exit 1; }
