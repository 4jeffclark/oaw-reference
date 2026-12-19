# hq-host OpenBao layout — recovery index (no secrets)

Authoritative sequences: `hq/hq-tools/secrets/README.md` + product-doc Appendix Implementation.G.  
HCL mirror: `hq/hq-tools/secrets/openbao.hcl.example` → live `/etc/openbao/openbao.hcl`.  
Unit snapshot: [`openbao.service`](./openbao.service).

## Host paths

| Path | Role |
|------|------|
| `/etc/openbao/openbao.hcl` | Server config (Raft + TLS localhost) — mirror under `hq/hq-tools/secrets/` |
| `/etc/openbao/openbao.env` | Optional EnvironmentFile (empty in sandbox at capture) |
| `/opt/openbao/data` | Raft data |
| `/opt/openbao/tls/tls.crt`, `tls.key` | Listener TLS (regenerable; **never git**) |
| `~agent1/.openbao/init.json` | Init output (unseal + root) — **host-local** |
| `~agent1/.openbao/root.token` | Operator convenience — **host-local** |
| `~agent1/.openbao/hq-materialize.role_id` | AppRole — **host-local** |
| `~agent1/.openbao/hq-materialize.secret_id` | AppRole — **host-local** |
| `~agent1/.openbao/hq-materialize.token` | Cached token — **host-local** |

Listener: `127.0.0.1:8200` only. Starts **sealed** after reboot → `hq/hq-tools/secrets/openbao-unseal-once.sh`.

## KV paths (names only)

| Path | Purpose |
|------|---------|
| `secret/oaw/models/xai` | `api_key` → LiteLLM `XAI_API_KEY` |
| `secret/oaw/models/kimi` | `api_key` → LiteLLM `KIMI_CODING_API_KEY` |
| `secret/oaw/models/openai` | Chat Completions key (not Codex OAuth) |
| `secret/oaw/ssh/ops` | Field SSH private key material for materialize inject |

## Helpers (repo)

| Script | Purpose |
|--------|---------|
| `hq/hq-tools/secrets/openbao-unseal-once.sh` | Unseal after reboot |
| `hq/hq-tools/secrets/openbao-approle-hq-materialize.sh` | AppRole + cabinet files |
| `hq/hq-tools/secrets/openbao-sync-litellm-commercial.sh` | Push keys + catalog to gateway-host |
