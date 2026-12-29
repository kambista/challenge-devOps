#!/usr/bin/env bash
# Ejecutado en el runner después de docker login.
set -euo pipefail
tag=${VERSION:-v$GITHUB_RUN_NUMBER}
scripts/validate.sh "$TARGET" "$SERVICE" "$tag"
image="ghcr.io/${GITHUB_REPOSITORY_OWNER,,}/$SERVICE:$tag"
source="$GITHUB_SERVER_URL/$GITHUB_REPOSITORY"
if [[ -n $VERSION ]]; then
  docker pull "$image"
elif result=$(docker pull "$image" 2>&1); then
  revision=$(docker inspect --format '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$image")
  [[ $revision == "$GITHUB_SHA" ]] || { echo "Etiqueta ocupada por otro commit" >&2; exit 1; }
else
  # GHCR puede devolver denied antes de la primera publicación de un paquete.
  if ! grep -Eqi 'manifest unknown|name unknown|not found' <<< "$result"; then
    if ! grep -qi denied <<< "$result" || [[ $GITHUB_RUN_ATTEMPT != 1 ]]; then
      echo "$result" >&2
      exit 1
    fi
    # No tratar un error de autorización de un paquete existente como una etiqueta libre.
    path="users/$GITHUB_REPOSITORY_OWNER"
    if [[ $(gh api "users/$GITHUB_REPOSITORY_OWNER" --jq .type) == Organization ]]; then
      path="orgs/$GITHUB_REPOSITORY_OWNER"
    fi
    if response=$(gh api "$path/packages/container/$SERVICE" 2>&1) || ! grep -q 'HTTP 404' <<< "$response"; then
      echo "No se pudo verificar la disponibilidad de $image" >&2
      exit 1
    fi
  fi
  docker build --label "org.opencontainers.image.source=$source" \
    --label "org.opencontainers.image.revision=$GITHUB_SHA" -t "$image" .
  docker push "$image"
fi
docker inspect "$image" | jq -e --arg repo "$source" '.[0].Config.Labels["org.opencontainers.image.source"] == $repo'
echo "IMAGE=$image" >> "$GITHUB_ENV"
{
  echo "### $TARGET · $image"
  docker inspect --format 'Commit de imagen `{{index .Config.Labels "org.opencontainers.image.revision"}}` · Digest `{{index .RepoDigests 0}}`' "$image"
} >> "$GITHUB_STEP_SUMMARY"
