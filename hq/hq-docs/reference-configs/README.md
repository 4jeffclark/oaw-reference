# Reference configs (sandbox)

Secret-free **host OS / service / install footprints** that Foundry, Forge, and HQ adapters do **not** emit. For operator reconstruction of infra units after host loss — not a second copy of factory or ops edit mirrors.

## Charter (in / out)

| In this tree | Out — use authoritative path instead |
|--------------|--------------------------------------|
| systemd units, install pins, path layouts, version captures | Forged defs / casts (`forge/`, `foundry/`) |
| Env **key names** only | Rendered agent runtime config (`openclaw.json`, Hermes profile YAML) |
| | Inference pins, Caddyfile, peer tables → HQ bindings + adapters |
| | LiteLLM catalog, OpenBao HCL, smoke script → `hq/hq-tools/secrets/` |
| | Host IPs / inventory rows → `hq/ops/compute/compute-inventory.csv` |

Refresh units and install notes when live host shape drifts. Do not snapshot adapter materialize outputs.

## Layout

| Folder | Host | What |
|--------|------|------|
| [`gateway-host/`](./gateway-host/) | inference gateway | LiteLLM/Ollama systemd, install pin, ChatGPT layout |
| [`hq-host/`](./hq-host/) | control plane | OpenBao systemd + layout/KV index |
| [`field-agents/`](./field-agents/) | agent-host-01 / runtime-01 | Gateway unit + runtime version captures only |
| [`SHARED-SSH-NETWORK.md`](./SHARED-SSH-NETWORK.md) | shared | SSH key conventions (not IP inventory) |

## Authoritative elsewhere

| Concern | Path |
|---------|------|
| LiteLLM catalog (edit + sync) | [`../../ops/secrets/litellm_config.commercial.example.yaml`](../../ops/secrets/litellm_config.commercial.example.yaml) |
| LiteLLM smoke | [`../../ops/secrets/smoke-litellm-models.sh`](../../ops/secrets/smoke-litellm-models.sh) |
| OpenBao HCL | [`../../ops/secrets/openbao.hcl.example`](../../ops/secrets/openbao.hcl.example) |
| ChatGPT OAuth ops | [`../../ops/secrets/CHATGPT-OAUTH.md`](../../ops/secrets/CHATGPT-OAUTH.md) |
| Secrets ops | [`../../ops/secrets/README.md`](../../ops/secrets/README.md) |
| Field rematerialize | `hq/hq-tools/runtime-adapters/{openclaw,hermes}/` + bindings |
| Forged archetype | `forge/ops/agents-forged/` |
| Host IPs / slots | [`../../ops/compute/compute-inventory.csv`](../../ops/compute/compute-inventory.csv) |
| Product Inference Catalog | [Open-Agent-Workbench-Product-Documentation.md](https://github.com/4jeffclark/openagentworkbench/blob/main/docs/Open-Agent-Workbench-Product-Documentation.md) |

## Capture stamp

- Captured / refreshed: **2026-09-07** (MVP5.16 HA); deconflicted **2026-09-07** (factory/HQ twins removed).
- LiteLLM on gateway-host: **1.95.0** (patched ChatGPT streaming — see `gateway-host/LITELLM-INSTALL.md`)
- OpenBao on hq-host: **v2.6.0**
- OpenClaw gateway unit pin: **2026.7.1-2** (see `field-agents/openclaw-gateway.service`)
- Hermes capture: see `field-agents/runtime-01-versions.txt`
