# OAW stack — sysadmin cheatsheets

Operator quick-reference for live MVP stack systems. Dense, secret-free, verify against installed versions and product-doc Implementation.

**Normative product law:** [Open-Agent-Workbench-Product-Documentation.md](https://github.com/4jeffclark/openagentworkbench/blob/main/docs/Open-Agent-Workbench-Product-Documentation.md)  
**Host footprints (units/install only):** [`../reference-configs/`](../reference-configs/)  
**Secrets edit mirrors:** [`../../ops/secrets/`](../../ops/secrets/)

## Sheets

| Sheet | System | Role |
|-------|--------|------|
| [`LiteLLM_Sysadmin_Cheat_Sheet.docx`](./LiteLLM_Sysadmin_Cheat_Sheet.docx) | LiteLLM (upstream) | General proxy/gateway ops (vendor-shaped) |
| [`OAW_LiteLLM_Sandbox_Cheat_Sheet.md`](./OAW_LiteLLM_Sandbox_Cheat_Sheet.md) | LiteLLM @ gateway-host | OAW sandbox overlay (`oaw/commission`, sync, smoke) |
| [`Ollama_Sysadmin_Cheat_Sheet.md`](./Ollama_Sysadmin_Cheat_Sheet.md) | Ollama | CPU on gateway-host + GPU peer backends |
| [`OpenBao_Sysadmin_Cheat_Sheet.md`](./OpenBao_Sysadmin_Cheat_Sheet.md) | OpenBao | Secrets issuance on hq-host |
| [`OpenClaw_Sysadmin_Cheat_Sheet.md`](./OpenClaw_Sysadmin_Cheat_Sheet.md) | OpenClaw | Managed field runtime + adapter |
| [`Hermes_Sysadmin_Cheat_Sheet.md`](./Hermes_Sysadmin_Cheat_Sheet.md) | Hermes | Managed field runtime + adapter |
| [`Cursor_Issued_Seat_Cheat_Sheet.md`](./Cursor_Issued_Seat_Cheat_Sheet.md) | Cursor | Issued-seat kit issue / claim |
| [`HQ_Ops_Cheat_Sheet.md`](./HQ_Ops_Cheat_Sheet.md) | HQ ops | Inventory, placement, deploy, SSH |
| [`Foundry_Forge_Authoring_Cheat_Sheet.md`](./Foundry_Forge_Authoring_Cheat_Sheet.md) | Foundry → Forge | Casts / forged defs (not daemons) |

## Stack in / out

**In (operable MVP):** OpenBao · LiteLLM · Ollama · OpenClaw · Hermes · Cursor issued seats · HQ inventory/placement/deploy · Foundry/Forge authoring.

**Out / deferred:** Proxmox create-destroy (R2.6) · PABS (Portable Agent Behaviors Stack) (MVP6) · Keycloak/OpenFGA/SPIFFE · Temporal/Langfuse as live ops · POC Alfred/alfred-host · archived POC tree.

## Shared conventions

| Item | Value |
|------|--------|
| Field / ops user | `agent1` |
| SSH identity | `~/.ssh/oaw-access` (`oaw-access@example.invalid`) |
| Inventory | `hq/ops/compute/compute-inventory.csv` |
| Inference pin (field baselines) | LiteLLM `oaw/commission` via binding `inference` |
| Compute lifecycle | Human operator only — agents do not create/destroy/rollback VMs |
| Authoritative IPs / slots | `hq/ops/compute/compute-inventory.csv` only — not duplicated in sheets |
| GPU Ollama peer | `192.0.2.133:11434` in LiteLLM catalog — **not** an inventory LXC row |

On conflict: **live implementation** (adapters, commercial YAML, scripts) wins over product-doc wording and over these sheets until updated.

Never paste keys, unseal material, or AppRole secret_ids into these sheets or into git.
