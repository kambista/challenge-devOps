#!/usr/bin/env bash
# Crea en un proyecto de GCP lo que usa el workflow. Se puede repetir: omite lo que ya existe.
# GKE y los pods generan costo mientras existan; gcp/teardown.sh los borra.
set -euo pipefail
project=${1:?proyecto de GCP}
region=${2:?región, por ejemplo us-central1}
repo=${3:?repositorio de GitHub, propietario/nombre}
[[ $repo =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || { echo 'Repositorio inválido' >&2; exit 2; }
cluster=kambista
bucket="$project-reports"
g=(gcloud --project "$project" --quiet)

"${g[@]}" services enable container.googleapis.com artifactregistry.googleapis.com \
  storage.googleapis.com iam.googleapis.com cloudresourcemanager.googleapis.com iamcredentials.googleapis.com sts.googleapis.com
number=$("${g[@]}" projects describe "$project" --format='value(projectNumber)')
pools="projects/$number/locations/global/workloadIdentityPools"

# Las etiquetas inmutables impiden sobrescribir una versión también desde fuera del workflow.
"${g[@]}" artifacts repositories describe reports --location "$region" >/dev/null 2>&1 ||
  "${g[@]}" artifacts repositories create reports --location "$region" \
    --repository-format docker --immutable-tags

"${g[@]}" storage buckets describe "gs://$bucket" >/dev/null 2>&1 ||
  "${g[@]}" storage buckets create "gs://$bucket" --location "$region" \
    --uniform-bucket-level-access --public-access-prevention

# Los nodos usan una cuenta con lo mínimo en vez de la predeterminada de Compute Engine.
nodes="reports-nodes@$project.iam.gserviceaccount.com"
"${g[@]}" iam service-accounts describe "$nodes" >/dev/null 2>&1 ||
  "${g[@]}" iam service-accounts create reports-nodes --display-name 'Nodos de GKE'
# Una cuenta recién creada tarda unos segundos en poder recibir roles.
for try in {1..10}; do
  "${g[@]}" projects add-iam-policy-binding "$project" --condition None --format none \
    --member "serviceAccount:$nodes" --role roles/container.defaultNodeServiceAccount && break
  [[ $try != 10 ]] || exit 1
  sleep 6
done
"${g[@]}" artifacts repositories add-iam-policy-binding reports --location "$region" --format none \
  --member "serviceAccount:$nodes" --role roles/artifactregistry.reader

"${g[@]}" container clusters describe "$cluster" --location "$region" >/dev/null 2>&1 ||
  "${g[@]}" container clusters create-auto "$cluster" --location "$region" --service-account "$nodes"

# GitHub obtiene credenciales temporales por OIDC, y solo desde este repositorio.
"${g[@]}" iam workload-identity-pools describe github --location global >/dev/null 2>&1 ||
  "${g[@]}" iam workload-identity-pools create github --location global
"${g[@]}" iam workload-identity-pools providers describe github --location global \
  --workload-identity-pool github >/dev/null 2>&1 ||
  "${g[@]}" iam workload-identity-pools providers create-oidc github --location global \
    --workload-identity-pool github --issuer-uri https://token.actions.githubusercontent.com \
    --attribute-mapping 'google.subject=assertion.sub,attribute.repository=assertion.repository' \
    --attribute-condition "assertion.repository == '$repo'"
workflow="principalSet://iam.googleapis.com/$pools/github/attribute.repository/$repo"
"${g[@]}" artifacts repositories add-iam-policy-binding reports --location "$region" --format none \
  --member "$workflow" --role roles/artifactregistry.writer
"${g[@]}" projects add-iam-policy-binding "$project" --condition None --format none \
  --member "$workflow" --role roles/container.developer

# La API solo puede crear objetos en el bucket: no leerlos, borrarlos ni reemplazarlos.
for ns in reports-qa reports-production; do
  "${g[@]}" storage buckets add-iam-policy-binding "gs://$bucket" --format none \
    --member "principal://iam.googleapis.com/$pools/$project.svc.id.goog/subject/ns/$ns/sa/reports-api" \
    --role roles/storage.objectCreator
done

cat <<EOF

Listo. Para que el workflow use GCP:
gh variable set GCP_REGION -R $repo --body $region
gh variable set GCP_WIF_PROVIDER -R $repo --body $pools/github/providers/github
gh variable set GCP_PROJECT_ID -R $repo --body $project
EOF
