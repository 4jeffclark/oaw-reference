# Ollama  ·  Sysadmin Cheat Sheet

OAW local model backends  ·  Inference Catalog sibling to LiteLLM  ·  compiled Sep 2026  ·  verify against live tags

**Mental model:** Ollama is the **local model runtime**. OAW agents do **not** call Ollama directly for commission baselines — they call **LiteLLM**, which fronts CPU Ollama on gateway-host and optional **GPU Ollama** on a peer host. Keep Ollama healthy so LiteLLM routes and background health stay honest; prefer gateway smoke over raw Ollama for product proofs.

## 1. Topology

| Role | Where | Endpoint |
|------|-------|----------|
| CPU Ollama | gateway-host (inventory) | `http://127.0.0.1:11434` (LiteLLM on same host) |
| GPU Ollama | Windows GPU peer (not a OAW LXC row) | `http://192.0.2.133:11434` — backends for qwen/gemma; first hop in `oaw/commission` |
| Agents | field hosts | Only via LiteLLM `:4000/v1` |

Cross-link: [`OAW_LiteLLM_Sandbox_Cheat_Sheet.md`](./OAW_LiteLLM_Sandbox_Cheat_Sheet.md) · upstream [`LiteLLM_Sysadmin_Cheat_Sheet.docx`](./LiteLLM_Sysadmin_Cheat_Sheet.docx)

## 2. Install / unit (gateway-host)

| Item | Value |
|------|--------|
| Serve | `/usr/local/bin/ollama serve` (typical package layout) |
| Unit | `/etc/systemd/system/ollama.service` |
| Drop-in | `ollama.service.d/keep-alive.conf` → `OLLAMA_KEEP_ALIVE=-1` |
| Footprint | `hq/hq-docs/reference-configs/gateway-host/ollama.service*` |
| LiteLLM coupling | `litellm.service` `Requires=` / waits on Ollama for local routes |

```bash
sudo systemctl status ollama
ollama list
ollama ps
curl -s http://127.0.0.1:11434/api/tags
```

## 3. Models you will actually see

| Location | Typical tags | Role |
|----------|--------------|------|
| gateway-host CPU | `llama3.2:3b` (catalog + smoke-local) | Plumbing — **not** in `oaw/commission` |
| gateway-host CPU | `llama3.2:1b` | May appear in `ollama list` / versions capture; **not** in commercial catalog |
| GPU peer | `qwen2.5:7b` | First hop inside `oaw/commission` |
| GPU peer | `gemma4:12b` | Discrete/matrix only; catalog forces `ollama_chat`, `num_ctx: 4096`, `think: false` (default 256K/think hangs or empty on 12 GiB) |

Exact aliases: `hq/hq-tools/secrets/litellm_config.commercial.example.yaml` — do not duplicate the full `model_list` here.

## 4. Secrets

Local Ollama: **none**. Commercial keys never belong in Ollama; they live in OpenBao → LiteLLM `litellm.env`.

## 5. Health / smoke

Prefer gateway:

```bash
# on gateway-host
bash ~/smoke-litellm-models.sh
# optional raw discrete matrix (includes ollama/* ids)
INCLUDE_DISCRETE=1 bash ~/smoke-litellm-models.sh
curl -s http://127.0.0.1:4000/health/liveliness
```

Repo script: `hq/hq-tools/secrets/smoke-litellm-models.sh`.

GPU peer quick probe (from gateway host):

```bash
curl -s --max-time 5 http://192.0.2.133:11434/api/tags
```

## 6. Ops rules that matter

| Rule | Why |
|------|-----|
| Keep-alive `-1` | Avoid cold-load churn on CPU models |
| Dead GPU must fail health as timeout | Do **not** set LiteLLM `health_check_ignore_transient_errors` — 408s must remove qwen from the request path |
| Commission pin is `oaw/commission` | Ordered GPU qwen → Kimi → Grok; local llama is not the HA virtual |
| Soft-wipe Ollama models ≠ host restore | Operator template rollback is separate when chosen |

## 7. On-call runbook (short)

| Symptom | Look at |
|---------|---------|
| LiteLLM `oaw/commission` slow (~8–30s) then OK | GPU peer down but still selected — background health / ignore-transient flag |
| Local llama works, qwen fails | `curl` GPU `:11434`; Windows Ollama service; firewall |
| `ollama list` empty after reboot | Models not pulled; disk; wrong user for model store |
| litellm fails to start mentioning ollama | `Requires=ollama.service`; Ollama crash loop |
| Agents hang on “local” | Confirm they hit LiteLLM virtual, not a client-side Ollama URL |

**Incident packet:** `ollama list` / `ps`, GPU tags curl, LiteLLM liveliness + last smoke, whether `health_check_ignore_transient_errors` is present in live YAML (it must not be).

## 8. Hierarchy to remember

GPU/CPU Ollama (backends) → LiteLLM catalog + router health → binding `inference.baseUrl` / `modelId` → OpenClaw / Hermes / Cursor clients.

**Sources:** Inference Catalog in product doc; `litellm_config.commercial.example.yaml`; `hq/hq-docs/reference-configs/gateway-host/`; Appendix Implementation.C / E (GPU host).
