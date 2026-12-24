#!/usr/bin/env bash
set -Eeuo pipefail

: "${NEXUS_API_KEY:?NEXUS_API_KEY is required}"
MODEL_PATH="${MODEL_PATH:-models/Qwen3.5-9B-Q4_K_M.gguf}"
PORT="${PORT:-8080}"
CONTEXT_SIZE="${CONTEXT_SIZE:-65536}"
CPU_THREADS="${CPU_THREADS:-$(nproc)}"

test -s "$MODEL_PATH" || { echo "Model file missing: $MODEL_PATH" >&2; exit 1; }

echo "Starting Qwen3.5-9B with context=$CONTEXT_SIZE and CPU threads=$CPU_THREADS"

exec llama-server \
  --model "$MODEL_PATH" \
  --host 127.0.0.1 \
  --port "$PORT" \
  --alias "qwen3.5-9b" \
  --ctx-size "$CONTEXT_SIZE" \
  --threads "$CPU_THREADS" \
  --threads-batch "$CPU_THREADS" \
  --batch-size 512 \
  --reasoning off \
  --api-key "$NEXUS_API_KEY" \
  --jinja
