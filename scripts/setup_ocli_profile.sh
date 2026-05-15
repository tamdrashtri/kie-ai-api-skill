#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
OPENAPI_DIR="${KIE_OPENAPI_DIR:-$HOME/.kie-ai-openapi}"
PROFILE="${KIE_OCLI_PROFILE:-kie}"
SPEC="${KIE_OPENAPI_SPEC:-$OPENAPI_DIR/kie-ai-openapi.yaml}"
BASE_URL="${KIE_API_BASE_URL:-https://api.kie.ai}"
PREFIX="${KIE_COMMAND_PREFIX:-kie_}"
TOKEN="${KIE_API_KEY:-}"

if [[ -z "$TOKEN" ]]; then
  echo "Set KIE_API_KEY before running this script." >&2
  exit 1
fi

if [[ ! -f "$SPEC" ]]; then
  mkdir -p "$OPENAPI_DIR"
  (
    cd "$OPENAPI_DIR"
    ruby "$REPO_DIR/scripts/harvest_kie_openapi.rb"
  )
fi

npx openapi-to-cli profiles add "$PROFILE" \
  --api-base-url "$BASE_URL" \
  --openapi-spec "$SPEC" \
  --api-bearer-token "$TOKEN" \
  --command-prefix "$PREFIX" >/dev/null

npx openapi-to-cli use "$PROFILE" >/dev/null
echo "Kie.ai ocli profile '$PROFILE' is ready."
