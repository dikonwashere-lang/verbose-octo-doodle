#!/usr/bin/env bash
set -Eeuo pipefail

MODEL_ID="${MODEL_ID:-unsloth/Qwen3.5-4B-GGUF}"
MODEL_QUANT="${MODEL_QUANT:-4}"
MODEL_PORT="${MODEL_PORT:-8081}"
CONTEXT_SIZE="${CONTEXT_SIZE:-65536}"
MISTRALRS_BIN="${MISTRALRS_BIN:-$HOME/.local/bin/mistralrs}"

if [ ! -x "$MISTRALRS_BIN" ]; then
  MISTRALRS_BIN="$(command -v mistralrs || true)"
fi
[ -n "$MISTRALRS_BIN" ] && [ -x "$MISTRALRS_BIN" ] || {
  echo "mistralrs executable not found" >&2
  exit 1
}

echo "Starting mistral.rs: $MODEL_ID (Q$MODEL_QUANT), context=$CONTEXT_SIZE, CPU-only"
exec "$MISTRALRS_BIN" serve \
  --model-id "$MODEL_ID" \
  --quant "$MODEL_QUANT" \
  --cpu \
  --host 127.0.0.1 \
  --port "$MODEL_PORT" \
  --max-model-len "$CONTEXT_SIZE" \
  --max-seqs 1 \
  --no-ui
