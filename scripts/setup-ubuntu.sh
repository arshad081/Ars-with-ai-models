#!/usr/bin/env bash
set -euo pipefail

model=${1:-qwen3:8b}
case "$model" in qwen3:8b|qwen3:4b) ;; *) echo 'Usage: bash scripts/setup-ubuntu.sh [qwen3:8b|qwen3:4b]' >&2; exit 2;; esac
export PATH="$HOME/.local/bin:$PATH"
export OLLAMA_HOST=http://127.0.0.1:11434

install_upstream() (
  work=$(mktemp -d)
  trap 'rm -rf -- "$work"' EXIT
  curl -fsSL "$1" -o "$work/install.sh"
  if [[ "$2" == goose ]]; then
    CONFIGURE=false bash "$work/install.sh"
  else
    sh "$work/install.sh"
  fi
)

if ! command -v ollama >/dev/null; then
  install_upstream https://ollama.com/install.sh ollama
fi

ready=false
for ((i=0; i<10; i++)); do
  if ollama list >/dev/null 2>&1; then ready=true; break; fi
  sleep 1
done
if [[ "$ready" != true ]]; then
  echo 'Ollama is not reachable at 127.0.0.1:11434. Start ollama serve in another terminal and rerun.' >&2
  exit 1
fi
ollama pull "$model"

if ! command -v goose >/dev/null; then
  install_upstream https://github.com/aaif-goose/goose/releases/download/stable/download_cli.sh goose
fi
goose --version
printf 'Ready. Start with: bash scripts/start-ubuntu.sh %s\n' "$model"
