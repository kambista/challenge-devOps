#!/usr/bin/env bash
set -euo pipefail
case "${1:-}" in
  qa|production) ;;
  *) echo "Ambiente inválido. Usa qa o production." >&2; exit 2 ;;
esac
case "${2:-}" in
  mongodb|reports-router|wait-for-mongo) echo "Nombre de servicio reservado" >&2; exit 2 ;;
esac
if [[ ! ${2:-} =~ ^[a-z]([a-z0-9-]{0,38}[a-z0-9])?$ ]]; then
  echo "Nombre de servicio inválido" >&2
  exit 2
fi
if [[ ! ${3:-} =~ ^v[1-9][0-9]*$ ]]; then
  echo "Versión inválida. Usa v1, v2, ..." >&2
  exit 2
fi
