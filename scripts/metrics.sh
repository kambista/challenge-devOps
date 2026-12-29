#!/usr/bin/env bash
# Únicamente para el laboratorio kind con certificados autofirmados de kubelet.
set -euo pipefail
cd "$(dirname "$0")/.."
context="kind-${CLUSTER:-kambista}"
[[ $(kubectl config current-context) == "$context" ]] || exit 1
k=(kubectl --context "$context" -n kube-system)
mkdir -p .artifacts
file=.artifacts/metrics.yaml
curl -fsSL --retry 3 https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.9.2/components.yaml -o "$file"
echo "2c8b89d78dadd8e0b73c8d00a684d5e5e067f622616ef0f6af9b0278638cf504  $file" | shasum -a 256 -c -
sed '/- --cert-dir=\/tmp/a\
        - --kubelet-insecure-tls
' "$file" | kubectl --context "$context" apply -f -
"${k[@]}" rollout status deployment/metrics-server --timeout=180s
"${k[@]}" wait --for=condition=Available apiservice/v1beta1.metrics.k8s.io --timeout=90s
for _ in {1..15}; do
  if "${k[@]}" top nodes; then exit 0; fi
  sleep 2
done
echo "El nodo aún no publica métricas" >&2
exit 1
