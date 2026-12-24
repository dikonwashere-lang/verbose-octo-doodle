#!/usr/bin/env bash
set -Eeuo pipefail

sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  build-essential cmake git libcurl4-openssl-dev libgomp1 python3 python3-pip

python3 -m pip install --break-system-packages -U huggingface_hub

git clone --depth 1 https://github.com/ggml-org/llama.cpp.git /tmp/llama.cpp
cmake -S /tmp/llama.cpp -B /tmp/llama.cpp/build \
  -DCMAKE_BUILD_TYPE=Release \
  -DGGML_NATIVE=OFF \
  -DGGML_OPENMP=ON \
  -DLLAMA_BUILD_SERVER=ON
cmake --build /tmp/llama.cpp/build --config Release --target llama-server -j2
sudo install -m 0755 /tmp/llama.cpp/build/bin/llama-server /usr/local/bin/llama-server

curl -fL --retry 3 \
  https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 \
  -o /tmp/cloudflared
sudo install -m 0755 /tmp/cloudflared /usr/local/bin/cloudflared

llama-server --version
cloudflared --version
