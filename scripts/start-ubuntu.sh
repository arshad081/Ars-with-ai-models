#!/usr/bin/env bash
set -euo pipefail

model=${1:-qwen3:8b}
case "$model" in qwen3:8b|qwen3:4b) ;; *) echo 'Usage: bash scripts/start-ubuntu.sh [qwen3:8b|qwen3:4b]' >&2; exit 2;; esac
export PATH="$HOME/.local/bin:$PATH"
export OLLAMA_HOST=http://127.0.0.1:11434
export GOOSE_PROVIDER=ollama GOOSE_MODEL="$model" GOOSE_MODE=approve

if ! command -v goose >/dev/null || ! command -v ollama >/dev/null; then
  echo 'Install goose and Ollama first: bash scripts/setup-ubuntu.sh' >&2
  exit 1
fi
if ! ollama show "$model" >/dev/null 2>&1; then
  echo "Start Ollama and run: ollama pull $model" >&2
  exit 1
fi
exec goose session
