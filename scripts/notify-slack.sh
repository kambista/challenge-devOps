#!/usr/bin/env bash
# Envía el resultado del despliegue a Slack. Sin SLACK_WEBHOOK_URL no hace nada.
set -euo pipefail
status=${1:?success, failure o cancelled}
if [[ -z ${SLACK_WEBHOOK_URL:-} ]]; then echo 'SLACK_WEBHOOK_URL sin configurar: no se notifica'; exit 0; fi
case "$status" in success) icon=':white_check_mark:';; cancelled) icon=':warning:';; *) icon=':x:';; esac
run="$GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID"
# jq escapa los valores: el nombre de una rama no puede romper el JSON.
payload=$(jq -n --arg text "$icon ${SERVICE:-?} en ${TARGET:-?}: $status · ${IMAGE:-sin imagen} · ${GITHUB_REF_NAME:-?} · <$run|ver ejecución>" '{text: $text}')
# La URL es un secreto: va por la entrada estándar para que no aparezca en la lista de procesos.
curl -fsS --max-time 10 --retry 2 -H 'Content-Type: application/json' -d "$payload" -o /dev/null -K - <<< "url = \"$SLACK_WEBHOOK_URL\""
echo 'Notificación enviada a Slack'
