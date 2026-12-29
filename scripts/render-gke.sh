#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
image=${1:?imagen de Artifact Registry por digest}
bucket=${2:?bucket privado}
[[ $image =~ ^[a-z0-9-]+-docker.pkg.dev/[a-z][a-z0-9-]+/reports/reports-api@sha256:[0-9a-f]{64}$ ]] || exit 2
[[ $bucket =~ ^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$ ]] || exit 2
out=.artifacts/gke
mkdir -p "$out"
cp k8s/{configmap,mongodb,api-service,api-deployment,mongo-policy,api-pdb}.yaml gke/identity.yaml "$out/"
sed "s/BUCKET_NAME/$bucket/" gke/kustomization.yaml > "$out/kustomization.yaml"
cat >> "$out/kustomization.yaml" <<YAML
images:
  - name: reports-api
    newName: ${image%@*}
    digest: ${image#*@}
YAML
kubectl kustomize "$out" > .artifacts/gke.yaml
[[ $(grep -Fc "image: $image" .artifacts/gke.yaml) == 2 ]]
! grep -Eq 'reports-local|BUCKET_NAME' .artifacts/gke.yaml || exit 1
