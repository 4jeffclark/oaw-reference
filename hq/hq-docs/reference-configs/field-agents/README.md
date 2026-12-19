# Field agent hosts — footprint only

**Captured:** 2026-09-07  
**Hosts:** agent-host-01, runtime-01 (IPs / slots: `hq/ops/compute/compute-inventory.csv`)

This folder holds **host service / version captures** only. Do **not** store rendered OpenClaw/Hermes config, Caddyfiles, inference pins, or smoke markers here — rematerialize from Forge + HQ bindings.

## Files

| File | Source |
|------|--------|
| [`openclaw-gateway.service`](./openclaw-gateway.service) | agent-host-01 `~/.config/systemd/user/openclaw-gateway.service` (unit shape / version pin) |
| [`runtime-01-versions.txt`](./runtime-01-versions.txt) | runtime-01 CLI / install capture |

## Rematerialize (authoritative)

| Concern | Path |
|---------|------|
| Forged archetype | `forge/ops/agents-forged/baseline/` |
| OpenClaw bindings + adapter | `hq/hq-tools/runtime-adapters/openclaw/bindings/` + `bin/materialize.py` |
| Hermes bindings + adapter | `hq/hq-tools/runtime-adapters/hermes/bindings/` + adapter materialize |
| Caddy TLS terminator | Adapter `hostProvision.caddyTlsTerminator` (not a tracked Caddyfile sample) |
| Inference pin (`oaw/commission`, base URL) | Binding `inference` block |

## Notes

- OpenClaw Control UI / gateway listens on loopback `:18789`; Caddy is applied by the OpenClaw adapter when enabled in bindings.
- Hermes is profile/CLI-based; no required system unit beyond optional user services.
