#!/usr/bin/env bash
set -Eeuo pipefail

sudo apt-get update
sudo apt-get install -y --no-install-recommends ca-certificates curl python3 python3-pip

python3 -m pip install --break-system-packages -U huggingface_hub

curl -fsSL https://mistralrs.dev/install.sh | sh -s -- --backend cpu --yes
echo "$HOME/.local/bin" >> "$GITHUB_PATH"
export PATH="$HOME/.local/bin:$PATH"

curl -fL --retry 3 \
  https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 \
  -o /tmp/cloudflared
sudo install -m 0755 /tmp/cloudflared /usr/local/bin/cloudflared

mistralrs --help
cloudflared --version
