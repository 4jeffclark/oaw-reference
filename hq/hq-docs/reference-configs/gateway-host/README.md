# gateway-host — inference gateway (host footprint)

**Host:** `gateway-host` (see `hq/ops/compute/compute-inventory.csv`)  
**Role:** LiteLLM OpenAI-compatible proxy + local CPU Ollama  
**Captured:** 2026-09-07 (MVP5.16 HA + async health routing)

## Live paths (this folder)

| Live path | This folder |
|-----------|-------------|
| `/etc/systemd/system/litellm.service` | [`litellm.service`](./litellm.service) |
| `/home/agent1/litellm.env` | [`litellm.env.example`](./litellm.env.example) (key names only) |
| `/etc/systemd/system/ollama.service` | [`ollama.service`](./ollama.service) |
| `/etc/systemd/system/ollama.service.d/keep-alive.conf` | [`ollama.service.d-keep-alive.conf`](./ollama.service.d-keep-alive.conf) |
| versions at capture | [`versions.txt`](./versions.txt) |
| ChatGPT token-dir layout | [`CHATGPT-LAYOUT.md`](./CHATGPT-LAYOUT.md) |
| LiteLLM install / patch pin | [`LITELLM-INSTALL.md`](./LITELLM-INSTALL.md) |

## Authoritative elsewhere (do not duplicate here)

| Concern | Path |
|---------|------|
| Catalog YAML (edit + sync source) | `hq/hq-tools/secrets/litellm_config.commercial.example.yaml` → live `/home/agent1/litellm_config.yaml` |
| Host smoke script | `hq/hq-tools/secrets/smoke-litellm-models.sh` → operator copy `~/smoke-litellm-models.sh` |
| Commercial key sync | `hq/hq-tools/secrets/openbao-sync-litellm-commercial.sh` |
| ChatGPT OAuth procedure | `hq/hq-tools/secrets/CHATGPT-OAUTH.md` |
| Inference pin for field agents | HQ bindings `inference.modelId` / `baseUrl` (not this tree) |

## Notes

- Listen: `0.0.0.0:4000` (Swagger `/docs` on the host).
- **Do not** set `health_check_ignore_transient_errors` on the live catalog — dead GPU must fail health as timeout and leave the request path.
- ChatGPT OAuth tokens stay under `CHATGPT_TOKEN_DIR` on this host (not OpenBao).
