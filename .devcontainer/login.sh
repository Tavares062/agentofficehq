#!/usr/bin/env bash
# Keep the entire login exchange in the user's terminal and the official Claude sign-in page.
set -euo pipefail
cd "$(dirname "$0")/.."
unset ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN CLAUDE_CODE_OAUTH_TOKEN
if [[ ! -x .devcontainer/node_modules/.bin/claude ]]; then
  echo 'Aguarde a instalação terminar. Se ela falhou, use npm run preparar.' >&2
  exit 1
fi
npm --prefix .devcontainer run entrar
if [[ -n "${CODESPACE_NAME:-}" && -n "${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-}" ]]; then
  echo "Abrir o escritório privado → https://${CODESPACE_NAME}-4317.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
else
  echo 'Abrir o escritório → http://127.0.0.1:4317'
fi
