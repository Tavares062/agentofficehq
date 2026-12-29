#!/usr/bin/env bash
# Codespaces handles authentication for the private port. Never publish this server.
set -euo pipefail
cd "$(dirname "$0")/.."
umask 077
export PORT=4317 HOST=127.0.0.1 LOCALE=pt_BR OFFICE_STARTER=1
export CLAUDE_BIN="$PWD/.devcontainer/node_modules/.bin/claude"
# Keep the server and its child processes independent of the editor's GitHub/API tokens.
unset GITHUB_TOKEN GH_TOKEN GITHUB_PAT ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN CLAUDE_CODE_OAUTH_TOKEN
if [[ -n "${CODESPACE_NAME:-}" && -n "${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-}" ]]; then
  export OFFICE_FORWARDED_ORIGIN="https://${CODESPACE_NAME}-${PORT}.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
fi
mkdir -p data
if [[ ! -x "$CLAUDE_BIN" || ! -x node_modules/.bin/tsx || ! -s dist/client/index.html ]]; then
  echo 'Instalação incompleta. Rode npm run preparar no terminal do Codespace.' >&2
  exit 1
fi
# Only a listener serving this app counts as a successful start.
ready() {
  curl -fsS --max-time 2 "http://$HOST:$PORT/api/team" 2>/dev/null | grep -q '"role"\|^\[\]$'
}
if ! ready; then
  nohup node --import tsx src/server/main.ts >data/office.log 2>&1 </dev/null &
  pid=$!
  for _ in {1..60}; do
    if ready; then break; fi
    if ! kill -0 "$pid" 2>/dev/null; then break; fi
    sleep 0.5
  done
  if ! ready; then
    tail -n 25 data/office.log >&2
    exit 1
  fi
fi
echo "Agent Office 3D · ${OFFICE_FORWARDED_ORIGIN:-http://127.0.0.1:4317}"
echo 'Na primeira vez, rode npm run entrar no terminal do Codespace para conectar o Claude Code.'
