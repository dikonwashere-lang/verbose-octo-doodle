#!/usr/bin/env bash
set -Eeuo pipefail

: "${NEXUS_API_KEY:?NEXUS_API_KEY is required}"
MODEL_PATH="${MODEL_PATH:-models/Qwen3.5-9B-Q4_K_M.gguf}"
PORT="${PORT:-8080}"
CONTEXT_SIZE="${CONTEXT_SIZE:-100000}"

test -s "$MODEL_PATH" || { echo "Model file missing: $MODEL_PATH" >&2; exit 1; }

exec llama-server \
  --model "$MODEL_PATH" \
  --host 127.0.0.1 \
  --port "$PORT" \
  --alias "qwen3.5-9b" \
  --ctx-size "$CONTEXT_SIZE" \
  --threads 4 \
  --batch-size 128 \
  --api-key "$NEXUS_API_KEY" \
  --jinja
