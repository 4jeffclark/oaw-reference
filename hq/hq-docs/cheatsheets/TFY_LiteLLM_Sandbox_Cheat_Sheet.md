# TFY LiteLLM Sandbox  ·  Ops Cheat Sheet

OAW overlay for oc-model-01  ·  companion to LiteLLM_Sysadmin_Cheat_Sheet.docx  ·  compiled Sep 2026  ·  aligned to litellm_config.commercial.example.yaml

**Mental model:** Sandbox LiteLLM is a **file-config gateway** (no Postgres/Redis product UI on the MVP path). Edit the checked-in mirror → sync to the host → restart. Field baselines pin **`tfy/commission`** so LiteLLM owns HA (GPU qwen → Kimi → Grok). Upstream LiteLLM features in the `.docx` (virtual keys, spend DB, multi-replica Redis) are **destination** — not how TFY runs today.

## 1. Host footprint

| Item | Value |
|------|--------|
| Host | oc-model-01 (`192.0.2.12` in inventory) |
| Listen | `0.0.0.0:4000` → agents use `http://192.0.2.12:4000/v1` |
| Swagger | `http://192.0.2.12:4000/docs` |
| Config | `/home/agent1/litellm_config.yaml` |
| Env | `/home/agent1/litellm.env` (OpenBao-synced keys; **never git**) |
| Venv | `/home/agent1/litellm-venv` · pin **1.95.0** patched ChatGPT streaming |
| Unit | `litellm.service` (footprint under `hq/hq-docs/reference-configs/oc-model-01/`) |

**Edit/sync source of truth:** `hq/hq-tools/secrets/litellm_config.commercial.example.yaml`  
**Sync:** `hq/hq-tools/secrets/openbao-sync-litellm-commercial.sh`

## 2. Virtuals and knobs (from commercial YAML)

| Model id | Role |
|----------|------|
| `tfy/commission` | Field commission / smoke HA — **only** group in `background_health_check_model_groups` |
| `tfy-commission` | Slash-stripped alias; `disable_background_health_check: true` |
| `tfy/smoke-local` / `tfy-smoke-local` | Plumbing only |
| Discrete `kimi/…`, `xai/…`, `ollama/…`, `chatgpt/…` | Specialty / matrix; not the managed pin |

| Setting | Value (impl) |
|---------|----------------|
| `litellm_settings.drop_params` | `true` |
| `router_settings` | `simple-shuffle`, `num_retries: 2`, `cooldown_time: 90`, `allowed_fails: 0` |
| Background health | `interval: 30`, `timeout: 5`, `enable_health_check_routing: true` |
| `health_check_ignore_transient_errors` | **Must not** be set — dead GPU 408s must leave the route |

Commission pool order: **GPU qwen → Kimi → Grok** (no local llama in the virtual).

## 3. Secrets / env (names only)

| Name | Source |
|------|--------|
| `XAI_API_KEY`, `KIMI_CODING_API_KEY`, … | OpenBao → sync → `litellm.env` |
| `CHATGPT_TOKEN_DIR` | Default `/home/agent1/.config/litellm/chatgpt` — host-local OAuth, **not** OpenBao |
| Master/salt/Postgres | Not used on the MVP file-config path |

Ops: `hq/hq-tools/secrets/CHATGPT-OAUTH.md`, host `chatgpt-oauth-login.sh` (repo mirror under `hq/hq-tools/secrets/`).

## 4. Smoke / liveliness

```bash
curl -s http://127.0.0.1:4000/health/liveliness
bash ~/smoke-litellm-models.sh
INCLUDE_DISCRETE=1 bash ~/smoke-litellm-models.sh
# repo: hq/hq-tools/secrets/smoke-litellm-models.sh
```

## 5. Client wiring (TFY)

Bindings set:

```text
inference.baseUrl = http://192.0.2.12:4000/v1
inference.modelId = tfy/commission
```

OpenClaw: skip client `models[]` failover when primary is `tfy/*` unless `modelFallbacks` explicit. Hermes: prefer ≥64K-capable backends on the virtual.

## 6. On-call (sandbox-specific)

| Symptom | Look at |
|---------|---------|
| Slow commission then OK | GPU dead + ignore-transient flag; warm `tfy/commission` health only |
| ChatGPT blocks systemd start | Missing/expired `auth.json` under `CHATGPT_TOKEN_DIR` — re-auth before restart |
| Sync “worked” but routes stale | Wrong CFG_SRC; service not restarted; sealed OpenBao during sync |
| Config drift | Live YAML vs `litellm_config.commercial.example.yaml` |

Full upstream surface: [`LiteLLM_Sysadmin_Cheat_Sheet.docx`](./LiteLLM_Sysadmin_Cheat_Sheet.docx). Install pin: `hq/hq-docs/reference-configs/oc-model-01/LITELLM-INSTALL.md`.

**Sources:** `hq/hq-tools/secrets/litellm_config.commercial.example.yaml`; product Inference Catalog (impl YAML wins on conflict).
