# OpenBao  ·  Sysadmin Cheat Sheet

OAW secrets issuance  ·  product-doc Appendix Implementation.G  ·  compiled Sep 2026  ·  verify against OpenBao on hq-host

**Mental model:** OpenBao on **hq-host** is the control-plane secret issuer. Loopback HTTPS only (`127.0.0.1:8200`). Adapters AppRole-login as `hq-materialize`, read KV (SSH ops key, commercial model keys), and inject onto field / inference hosts. Casts and forged defs never hold secret values. After every reboot the server starts **sealed** — unseal before materialize or LiteLLM sync.

## 1. Host, unit, first checks

| Item | Value |
|------|--------|
| Host | hq-host (see `hq/ops/compute/compute-inventory.csv`) |
| Binary | `/usr/bin/bao` |
| Config | `/etc/openbao/openbao.hcl` (mirror: `hq/hq-tools/secrets/openbao.hcl.example`) |
| Unit | `openbao.service` → `bao server -config=/etc/openbao/openbao.hcl` (user `openbao`) |
| Data / TLS | `/opt/openbao/data`, `/opt/openbao/tls/` (**never git**) |
| Capture pin | OpenBao **v2.6.0** (see `hq/hq-docs/reference-configs/hq-host/`) |

```bash
export BAO_ADDR=https://127.0.0.1:8200
export BAO_SKIP_VERIFY=1          # package self-signed cert
bao status
sudo systemctl status openbao
```

## 2. Secrets that will ruin your weekend if mishandled

| Secret / path | Purpose | Ops rule |
|---------------|---------|----------|
| `~agent1/.openbao/init.json` | Unseal key(s) + root token from init | Host-local only. Never git. Offline backup. |
| `~agent1/.openbao/root.token` | Operator CLI convenience | Host-local. Prefer AppRole for automation. |
| `hq-materialize.role_id` / `.secret_id` | AppRole cabinet for adapters | Host-local. Rotate via `openbao-approle-hq-materialize.sh`. |
| `secret/oaw/ssh/ops` | Field SSH private key for materialize inject | KV payload; source is hq-host `~/.ssh/oaw-access`. |
| `secret/oaw/models/{xai,kimi,openai}` | Commercial API keys → LiteLLM env | Sync with `openbao-sync-litellm-commercial.sh`. |
| Raft data under `/opt/openbao/data` | Durability | Losing it without unseal/init backup = rebuild. |

## 3. After reboot (always)

```bash
cd "$OAW_OS_ROOT"   # OS checkout on hq-host
bash hq/hq-tools/secrets/openbao-unseal-once.sh
# expect UNSEAL_OK / Sealed false
bao status
```

Until unsealed: AppRole login fails, adapter SSH inject fails, LiteLLM commercial sync fails.

## 4. Helper scripts (`hq/hq-tools/secrets/`)

| Script | Purpose |
|--------|---------|
| `openbao-init-unseal.sh` | First-time init (if needed) + unseal from `init.json` |
| `openbao-unseal-once.sh` | Unseal after reboot |
| `openbao-enable-kv.sh` | Enable KV v2 + bashrc `BAO_*` |
| `openbao-approle-hq-materialize.sh` | Policy + AppRole + local cabinet files |
| `openbao-import-alfred-host-models-and-ssh.sh` | Seed KV from operator sources — default host `OC01_HOST=alfred-host` is **POC Alfred** path; current-MVP commercial keys usually arrive via sync/operator, not alfred-host |
| `openbao-sync-litellm-commercial.sh` | Push keys + catalog YAML to gateway-host |
| `chatgpt-oauth-login.sh` | ChatGPT device-code re-auth on **gateway-host** (not OpenBao) — see `CHATGPT-OAUTH.md` |

## 5. KV layout (names only)

| Path | Fields |
|------|--------|
| `secret/oaw/models/xai` | `api_key` → `XAI_API_KEY` |
| `secret/oaw/models/kimi` | `api_key` → `KIMI_CODING_API_KEY` |
| `secret/oaw/models/openai` | `api_key` → Chat Completions (not Codex OAuth) |
| `secret/oaw/ssh/ops` | `private_key`, `fingerprint`, … |

Release gaps (not in KV yet): Slack tokens, OpenAI Codex OAuth, memorySearch keys.

## 6. Adapter / workstation hop

| Where you run materialize | OpenBao access |
|---------------------------|----------------|
| On hq-host as `agent1` | Local AppRole files; omit `openbao.viaSsh` in bindings |
| Windows workstation | Bindings set `openbao.viaSsh` → SSH hop to hq-host, then AppRole |

Field hosts never speak to OpenBao on the LAN — only hq-host listens on loopback.

## 7. Health / smoke

| Check | Pass signal |
|-------|-------------|
| `bao status` | Sealed = false |
| `openbao-unseal-once.sh` | `UNSEAL_OK` |
| Adapter materialize with `openbao.enabled` | SSH inject + KV read succeed |
| LiteLLM sync | gateway-host `litellm.env` refreshed; service restarts cleanly |

## 8. On-call runbook (short)

| Symptom | Look at |
|---------|---------|
| Materialize cannot fetch SSH key | Sealed? AppRole files present? `viaSsh` wrong from workstation? |
| `bao status` connection refused | `systemctl status openbao`; HCL bind still `127.0.0.1`? |
| TLS verify errors | `BAO_SKIP_VERIFY=1` for sandbox self-signed |
| LiteLLM missing commercial routes after sync | KV keys empty; sync script exit; sealed during sync |
| Lost unseal key | Restore from offline backup of `init.json` — there is no OAW cloud recovery |

**Incident packet:** `bao status`, unit journal, redacted HCL, whether sealed, last reboot, last sync/materialize window. Never paste unseal keys or secret_ids.

## 9. Hierarchy to remember

Operator offline backup → OpenBao (sealed/unsealed) → AppRole `hq-materialize` → KV paths → adapter inject / LiteLLM sync. Product artifacts (casts, forged, bindings examples) stay secret-free.

**Sources:** `hq/hq-tools/secrets/README.md`, `openbao.hcl.example`, product-doc Appendix Implementation.G, `hq/hq-docs/reference-configs/hq-host/`.
