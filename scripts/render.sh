#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
target=${1:?qa o production}
service=${2:?servicio}
image=${3:?imagen con versión}
scripts/validate.sh "$target" "$service" "${image##*:}"
[[ $image =~ ^([a-z0-9._-]+/)*[a-z0-9_-]+:v[1-9][0-9]*$ ]] || exit 2
out=.artifacts
mkdir -p "$out/input"
# Solo se sustituyen valores previamente validados. Skaffold resuelve la imagen.
sed "s/reports-local/reports-$target/g" k8s/namespace.yaml > "$out/namespace.yaml"
for file in api-deployment api-service configmap mongodb api-pdb api-hpa mongo-policy ingress/controller ingress/route; do
  sed -e "s/reports-local/reports-$target/g" \
      -e "s/APP_ENV: \"local\"/APP_ENV: \"$target\"/" \
      -e "/image: /!s/reports-api/$service/g" \
      "k8s/$file.yaml" > "$out/input/${file##*/}.yaml"
done
# Solo el HPA controla las réplicas de la API después del primer despliegue.
sed '/^  replicas:/d' "$out/input/api-deployment.yaml" > "$out/api.yaml"
mv "$out/api.yaml" "$out/input/api-deployment.yaml"
printf '{"builds":[{"imageName":"reports-api","tag":"%s"}]}\n' "$image" > "$out/images.json"
skaffold render --offline --digest-source=tag --build-artifacts="$out/images.json" --output="$out/rendered.yaml"
grep -Fq "image: $image" "$out/rendered.yaml" || { echo "Imagen no resuelta" >&2; exit 1; }
