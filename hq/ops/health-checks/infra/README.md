# Supporting-infra health check

Read-only probe of **OAW sandbox supporting infrastructure**. It does **not** test field agent runtimes (no OpenClaw, Hermes, agent-host-*, or runtime-*).

Run on **hq-host** as **agent1**. The checker never restarts units, never writes on remote hosts, never pulls models, and never prints secret values.

## Install / run (hq-host)

```bash
# as agent1 on hq-host
cd $OAW_INSTANCE_ROOT
git pull
bash hq/ops/health-checks/infra/oaw-health.sh
```

Optional:

```bash
bash hq/ops/health-checks/infra/oaw-health.sh -v
bash hq/ops/health-checks/infra/oaw-health.sh --json
bash hq/ops/health-checks/infra/oaw-health.sh gpu litellm
bash hq/ops/health-checks/infra/oaw-health.sh -h
```

`--json` writes `hq/ops/health-checks/runs/<UTC timestamp>.json` (that directory is gitignored). `-v` prints a sanitized raw snippet under **FAIL** lines only.

Addresses, users, ports, and model names live in [`hosts.env`](hosts.env) (no secrets). Override any variable by exporting it before launch. Host IPs are authoritative in `hq/ops/compute/compute-inventory.csv`.

SSH uses `~/.ssh/oaw-access`, user `agent1`, `BatchMode` + `ConnectTimeout` so a dead host fails fast instead of hanging.

## Exit codes

| Code | Meaning |
|------|---------|
| 0 | Every check **PASS** (no FAIL, no WARN) |
| 1 | At least one **FAIL** |
| 2 | No FAIL, but at least one **WARN** |

## Test points

### network (`NET-`)

| ID | What | Expected |
|----|------|----------|
| NET-01 | TCP 22 to gateway-host (`192.0.2.12`) | port open |
| NET-02 | SSH `agent1@gateway-host` with `oaw-access` | `ssh_ok` |
| NET-03 | TCP `192.0.2.133:11434` from hq-host | port open; **WARN** if hq-host cannot route there |

### openbao (`BAO-`)

Loopback HTTPS on hq-host only. No KV reads, no unseal, no tokens.

| ID | What | Expected |
|----|------|----------|
| BAO-01 | `systemctl is-active openbao.service` | `active` |
| BAO-02 | `GET https://127.0.0.1:8200/v1/sys/health` (TLS skip-verify for the sandbox cert) | HTTP 200 and `sealed=false` |

### gateway (`GW-`)

Remote checks over SSH to gateway-host.

| ID | What | Expected |
|----|------|----------|
| GW-01 | `ollama.service` | `active` |
| GW-02 | `litellm.service` | `active` |
| GW-03 | root filesystem used percent | **WARN** if `>= 85%` |
| GW-04 | memory used percent (`MemTotal-MemAvailable`) | **WARN** if `>= 90%` |
| GW-05 | unique `model_name` values in live `/home/agent1/litellm_config.yaml` vs repo `hq/hq-tools/secrets/litellm_config.commercial.example.yaml` | sets match |

### ollama-cpu (`CPU-`)

CPU Ollama is loopback `127.0.0.1:11434` on gateway-host (probed via SSH). No `ollama pull`.

| ID | What | Expected |
|----|------|----------|
| CPU-01 | `GET /api/tags` | HTTP 200 |
| CPU-02 | model list includes `llama3.2:3b` | present |

### ollama-gpu (`GPU-`)

Windows GPU peer `192.0.2.133:11434`. hq-host cannot SSH to Windows; HTTP is probed **from the gateway** (required) and **from hq-host** (reported; WARN if not routable). No model pulls.

| ID | What | Expected |
|----|------|----------|
| GPU-01 | `GET /api/tags` via SSH to gateway-host then HTTP to `192.0.2.133:11434` | HTTP 200 |
| GPU-02 | `GET /api/tags` directly from hq-host | HTTP 200; **WARN** if not routable |
| GPU-03 | `qwen2.5:7b` in tags | present |
| GPU-04 | `POST /api/generate` prompt `Reply with exactly: ok` (30s timeout) | response contains `ok` |
| GPU-05 | `GET /api/ps` for qwen | `size_vram / size >= 0.90` (on GPU). Partial offload is WARN; CPU-only / not loaded is FAIL |
| GPU-06 | `gemma4:12b` in tags | present; **WARN** if absent (optional) |

### litellm (`LLM-`)

LiteLLM on gateway-host `:4000` (file-config, no master key on the MVP path). Does **not** call `GET /health` (that endpoint hits backends).

| ID | What | Expected |
|----|------|----------|
| LLM-01 | `GET /health/liveliness` | HTTP 200, body contains `alive` |
| LLM-02 | `GET /health/readiness` | HTTP 200 (file-config DB field is typically `Not connected`) |
| LLM-03 | live YAML must not set `health_check_ignore_transient_errors` | key absent |
| LLM-04 | `/home/agent1/.config/litellm/chatgpt/auth.json` exists (file presence only; contents never read) | present; **WARN** if missing |
| LLM-05 | `journalctl -u litellm.service --since '1 hour ago' -p err` line count | 0; **WARN** if any (or unread) |
| LLM-06 | `POST /v1/chat/completions` model `oaw/commission` prompt `Reply with exactly: ok` (30s) | HTTP 200, content contains `ok` |
| LLM-07 | same for `oaw/smoke-local` | HTTP 200, content contains `ok` |

## Layout

```
hq/ops/health-checks/infra/oaw-health.sh
hq/ops/health-checks/infra/hosts.env
hq/ops/health-checks/infra/lib/common.sh
hq/ops/health-checks/infra/modules/10-network.sh
hq/ops/health-checks/infra/modules/20-openbao.sh
hq/ops/health-checks/infra/modules/30-gateway-host.sh
hq/ops/health-checks/infra/modules/40-ollama-cpu.sh
hq/ops/health-checks/infra/modules/50-ollama-gpu.sh
hq/ops/health-checks/infra/modules/60-litellm.sh
```
