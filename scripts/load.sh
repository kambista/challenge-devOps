#!/usr/bin/env bash
# Ensayo opcional de 75 s en el kind de QA, con concurrencia acotada.
set -euo pipefail
k=(kubectl --context "kind-${CLUSTER:-kambista}" -n reports-qa)
"${k[@]}" wait --for=condition=ScalingActive hpa/reports-api --timeout=120s
image=$("${k[@]}" get deploy reports-api -o jsonpath='{.spec.template.spec.containers[0].image}')
"${k[@]}" run "load-$$" --rm -i --image="$image" --image-pull-policy=Never --restart=Never --command -- node -e '
const end=Date.now()+75000;
let ok=0, errors=0;
async function request() {
  while (Date.now()<end) {
    try {
      const r=await fetch("http://reports-api/health",{signal:AbortSignal.timeout(3000)});
      await r.text();
      r.ok ? ok++ : errors++;
    } catch { errors++; }
  }
}
Promise.all(Array.from({length:6},request)).then(()=>{
  console.log({ok,errors});
  if (!ok || errors) process.exitCode=1;
})'
