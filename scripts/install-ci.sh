#!/usr/bin/env bash
set -euo pipefail
# Runner Linux x86_64. Verificar ambas herramientas antes de ejecutarlas.
mkdir -p "$RUNNER_TEMP/bin"
cd "$RUNNER_TEMP/bin"
curl -fsSL --retry 3 https://github.com/kubernetes-sigs/kind/releases/download/v0.33.0/kind-linux-amd64 -o kind
curl -fsSL --retry 3 https://github.com/GoogleContainerTools/skaffold/releases/download/v2.26.0/skaffold-linux-amd64 -o skaffold
sha256sum --check <<'SUMS'
aee6151561422756b764a4ae28e7f44cda5af5a9eead3cc9985112b1de8d8e0d  kind
29ddc9e660d7a244ed8e896391720c0c9ffb30c8a388df0714ff868f58597f8e  skaffold
SUMS
chmod +x kind skaffold
echo "$PWD" >> "$GITHUB_PATH"
