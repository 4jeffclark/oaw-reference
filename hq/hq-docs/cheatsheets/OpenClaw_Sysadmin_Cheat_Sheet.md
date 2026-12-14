# OpenClaw  ·  Sysadmin Cheat Sheet

OAW managed field runtime  ·  hq/hq-tools/runtime-adapters/openclaw  ·  compiled Sep 2026  ·  verify against host pin

**Mental model:** OpenClaw is an **employee execution environment**. Foundry/Forge declare intent; HQ bindings name host, peers, OpenBao, and LiteLLM; the **adapter** materializes workspace files + `openclaw.json` + connectivity + optional Caddy. Operators rematerialize from forge+bindings — do not hand-edit live config as source of truth. Gateway listens on **loopback :18789**; Control UI is HTTPS via Caddy when enabled.

## 1. Sandbox hosts

| Host | Role |
|------|------|
| oc05 | mvp3 no-regression baseline (preserve) |
| oc04 | mvp3-admin-stub / employee-stub lineage |
| Inventory | `hq/ops/compute/compute-inventory.csv` |

Gateway pin (unit capture): OpenClaw **2026.7.1-2** — `hq/hq-docs/reference-configs/field-agents/openclaw-gateway.service`

## 2. Key paths (field host)

| Path | Role |
|------|------|
| `~/.openclaw/workspace/` | `IDENTITY.md`, `SOUL.md`, `AGENTS.md` (forged projections) |
| `~/.openclaw/openclaw.json` | Runtime config (adapter-owned) |
| `~/.config/systemd/user/openclaw-gateway.service` | User gateway unit |
| `~/.ssh/oaw-access`, `~/.ssh/config` | Connectivity enactment |
| `/etc/caddy/Caddyfile` | TLS terminator → `127.0.0.1:18789` (adapter `hostProvision`) |

## 3. Secrets that will ruin your weekend

| Item | Rule |
|------|------|
| Gateway auth token in `openclaw.json` | Never commit. `show-control-ui-url` prints URL + token locally. |
| OpenBao AppRole / SSH private key | Injected at materialize; not in bindings JSON |
| Binding `*.json` (non-example) | May contain workstation key paths — keep gitignored |
| Soft wipe `~/.openclaw` | **Not** a substitute for operator template rollback when chosen |

## 4. Adapter CLI (from repo root)

```text
python hq/hq-tools/runtime-adapters/openclaw/bin/materialize.py <verb> \
  --forged <path> --bindings <path> [--staging <path>]
```

| Verb | Role |
|------|------|
| `render-staging` | Local forge+bindings → staging artifacts |
| `install-runtime` | Install OpenClaw on target |
| `provision-host` | Caddy TLS (forge-independent default) |
| `approve-devices` / `approve-control-ui` | Device / Control UI pairing |
| `materialize-instance` | Install + connectivity + configure + files + Caddy + approve |
| `validate-runtime` | Validate (incl. Caddy when enabled) |
| `commission-smoke` | L0 marker dialogue |
| `commission-suite` | L0–L3 (+ optional L4) cross-runtime suite |
| `interview-agents` | Comparative multi-host interview report |
| `materialize-all` | Full pipeline + receipt |
| `show-control-ui-url` | HTTPS UI URL + token |
| `show-host-checklist` | Operator notes for the target host |
| `export-state` / `import-state` | **Stub** exit 3 (Release R4) |

Workstation: copy `*.example.json` → gitignored `*.json`; set `openbao.viaSsh.sshKeyPath`. On hq-01: use `hq-01.local.*.json` and omit viaSsh.

## 5. Proven rematerialize (hq-01 local shape)

```bash
cd ~/src/teamfoundry.ai
# OpenBao unsealed
python3 hq/hq-tools/runtime-adapters/openclaw/bin/materialize.py materialize-all \
  --forged forge/ops/agents-forged/mvp3/forged-agent.json \
  --bindings hq/hq-tools/runtime-adapters/openclaw/bindings/hq-01.local.oc05.mvp3.json \
  --staging hq/ops/runtime/openclaw/staging/mvp3-oc05
```

Inference pin lives in bindings: `tfy/commission` @ LiteLLM `:4000/v1`.

## 6. Field smoke (after commission)

```bash
# on oc05 — PATH includes ~/.npm-global/bin
openclaw agent --agent main -m 'Reply with exactly: ok'
```

Marker expect (mvp3): `TeamFoundry mvp3 forged-context marker` via `commission-smoke` / suite.

Prefer Control UI / `models status` over asking the agent “which model?”.

## 7. systemd (user)

```bash
systemctl --user status openclaw-gateway
systemctl --user restart openclaw-gateway
loginctl enable-linger agent1   # if user units die on logout
```

Leftover `openclaw-gateway` crash-loops on **non-OpenClaw** hosts (hq-01, hermes, oc-model) are template noise — disable; not a product service there.

## 8. On-call runbook (short)

| Symptom | Look at |
|---------|---------|
| SSH inject fails | OpenBao sealed; AppRole; viaSsh hop |
| Control UI pairing stuck | `approve-control-ui` / `approve-devices --wait 120` |
| Bootstrap ritual / wrong persona | Rematerialize; `skipBootstrap` in bindings |
| Slow replies | LiteLLM / GPU health — not OpenClaw first |
| Gateway down | User unit status; node path; port 18789 |
| Caddy 502 | Gateway not listening loopback; Caddyfile origin mismatch |
| Greenfield “wipe” incomplete | Operator template rollback, then materialize |

**Incident packet:** OpenClaw version, binding model id, LiteLLM smoke, OpenBao sealed?, gateway unit status, last materialize receipt. No tokens in the packet.

## 9. Hierarchy to remember

Cast → Forged def → Bindings → Adapter materialize → live OpenClaw host. Rematerialize wins over hand-edits.

**Sources:** `hq/hq-tools/runtime-adapters/openclaw/README.md`; product Implementation → OpenClaw adapter + Appendix A/D/E; forge `mvp3/`.
