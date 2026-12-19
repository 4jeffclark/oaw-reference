# hq-host — OpenBao secrets host (host footprint)

**Host:** `hq-host` (see `hq/ops/compute/compute-inventory.csv`)  
**Role:** OpenBao (loopback HTTPS), AppRole cabinet, LiteLLM key sync origin  
**Captured:** 2026-09-07

## Live paths (this folder)

| Live path | This folder |
|-----------|-------------|
| systemd unit (`systemctl cat openbao`) | [`openbao.service`](./openbao.service) |
| versions at capture | [`versions.txt`](./versions.txt) |
| AppRole / KV / TLS index | [`OPENBAO-LAYOUT.md`](./OPENBAO-LAYOUT.md) |
| `/etc/openbao/openbao.env` | empty in sandbox at capture — not stored |
| `~agent1/.openbao/*` | **never git** (init/unseal/AppRole) |

## Authoritative elsewhere

| Concern | Path |
|---------|------|
| HCL (checked-in mirror) | `hq/hq-tools/secrets/openbao.hcl.example` → live `/etc/openbao/openbao.hcl` |
| Ops sequences | `hq/hq-tools/secrets/README.md` + product-doc Appendix Implementation.G |
| Unseal | `hq/hq-tools/secrets/openbao-unseal-once.sh` |

## Notes

- Starts **sealed** after reboot; unseal before AppRole/KV use.
- Listener is `127.0.0.1:8200` only (not LAN-exposed).
