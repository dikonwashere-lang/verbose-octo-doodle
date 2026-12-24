# NEXUS AI Runner

A temporary OpenAI-compatible Qwen3.5-9B inference API running inside a GitHub Actions Ubuntu runner and exposed through a Cloudflare Quick Tunnel.

## Features

- Qwen3.5-9B Q4_K_M using llama.cpp CPU inference.
- OpenAI-compatible API at `/v1`.
- Bearer API-key authentication.
- Temporary HTTPS endpoint via Cloudflare Quick Tunnel.
- Watchdog restarts the model and tunnel processes while the job is alive.

## Important limitations

This is an experimental temporary runner, not permanent hosting. GitHub-hosted runners have finite CPU, RAM, disk and job duration. This workflow is capped at 350 minutes and ends when GitHub terminates or cancels the job. A watchdog cannot keep a terminated runner alive.

The Q4_K_M model file is approximately 5.8 GB. Compilation plus model download and CPU inference may be slow or fail if the hosted runner runs out of resources. Successful operation is not guaranteed on the standard hosted runner.

Cloudflare Quick Tunnel URLs are temporary and can change after a tunnel restart. Do not expose sensitive data or use this for production workloads.

## Setup

1. In this repository, open **Settings → Secrets and variables → Actions**.
2. Add a repository secret named `NEXUS_API_KEY` with a long random value.
3. Open **Actions → NEXUS AI Runner → Run workflow**.
4. Wait for llama.cpp compilation and the model download.
5. Find the log line `NEXUS_PUBLIC_URL=https://...` in the running job.
6. Keep the Actions job running. Cancelling it or reaching its timeout stops the API.

## API request

Base URL: `https://YOUR-TRY-CLOUDFLARE-URL.trycloudflare.com/v1`

Authentication header: `Authorization: Bearer YOUR_NEXUS_API_KEY`

```bash
curl https://YOUR-TRY-CLOUDFLARE-URL.trycloudflare.com/v1/chat/completions \
  -H "Authorization: Bearer YOUR_NEXUS_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "qwen3.5-9b",
    "messages": [{"role": "user", "content": "Write a Python function to reverse a string."}],
    "max_tokens": 512
  }'
```

## OpenCode

Merge `config/opencode.json` into your OpenCode config. Replace the temporary tunnel URL and API key placeholders. Select:

`nexus-runner/qwen3.5-9b`

Never commit your real API key.

## Troubleshooting

- **Missing secret:** Add `NEXUS_API_KEY` in repository Actions secrets.
- **Disk/RAM failure:** Standard hosted runners may not have enough resources for the build and model together. Inspect the failed step logs.
- **No tunnel URL:** Check the tunnel process output in `logs/tunnel.log`.
- **Slow responses:** CPU-only 9B inference can be slow, especially under shared hosted-runner resources.

## Model details

GGUF source: https://huggingface.co/axteam/Qwen3.5-9B-GGUF

The published Q4_K_M file is approximately 5.8 GB. The GGUF repository provides a text-only model; it does not include the vision encoder.

## License

The model derivative is listed as Apache-2.0 by its publisher. llama.cpp and Cloudflare have their own licenses and terms.
