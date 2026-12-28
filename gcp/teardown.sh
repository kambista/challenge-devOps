#!/usr/bin/env bash
# Borra lo que genera costo por existir: el clúster y el bucket con sus reportes. No se puede deshacer.
# Conserva las imágenes y los permisos. Para borrar todo: gcloud projects delete <proyecto>.
set -euo pipefail
project=${1:?proyecto de GCP}
region=${2:?región}
read -rp "Se borrarán el clúster kambista y gs://$project-reports con todo su contenido. Escribe el proyecto para confirmar: " answer
[[ $answer == "$project" ]] || { echo 'Cancelado' >&2; exit 1; }
g=(gcloud --project "$project" --quiet)
status=0
"${g[@]}" container clusters delete kambista --location "$region" || status=1
"${g[@]}" storage rm --recursive "gs://$project-reports" || status=1
echo 'Clústeres que quedan en el proyecto:'
"${g[@]}" container clusters list
exit "$status"
