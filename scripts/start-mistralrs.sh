#!/usr/bin/env bash
set -Eeuo pipefail

MODEL_ID="${MODEL_ID:-unsloth/Qwen3.5-4B-MTP-GGUF}"
MODEL_PORT="${MODEL_PORT:-8081}"
CONTEXT_SIZE="${CONTEXT_SIZE:-65536}"
KINETIC_BIN="${KINETIC_BIN:-$HOME/.local/bin/kinetic}"

if [ ! -x "$KINETIC_BIN" ]; then
  KINETIC_BIN="$(command -v kinetic || true)"
fi
[ -n "$KINETIC_BIN" ] && [ -x "$KINETIC_BIN" ] || {
  echo "kinetic executable not found" >&2
  exit 1
}

echo "Starting Kinetic with $MODEL_ID, context=$CONTEXT_SIZE, CPU-only"
exec "$KINETIC_BIN" serve -hf "$MODEL_ID" \
  --device cpu \
  --host 127.0.0.1 \
  --port "$MODEL_PORT" \
  --alias "qwen3.5-4b" \
  --ctx-size "$CONTEXT_SIZE" \
  --threads "$(nproc)" \
  --reasoning off
