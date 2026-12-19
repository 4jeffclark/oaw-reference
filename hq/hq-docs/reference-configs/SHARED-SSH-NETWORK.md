# Shared SSH conventions — recovery note

Secret-free. Private keys never belong in git (`secret/oaw/ssh/ops` / host `~/.ssh/oaw-access`).

**Hostnames, IPs, and slot status:** `hq/ops/compute/compute-inventory.csv` (authoritative).  
**Field peer aliases enacted at materialize:** HQ binding `connectivityEnactment.peers` (not duplicated here).

## Key material

| Item | Convention |
|------|------------|
| Operator / field identity | `~/.ssh/oaw-access` (ed25519) on hq-host and injected to field hosts at materialize |
| Workstation | Often the same key as `~/.ssh/oaw-access` |
| `authorized_keys` comment marker | `oaw-access@example.invalid` |
| Key type | `ssh-ed25519` |

Field hosts: materialize/adapters ensure the ops public key is present. Do not freestyle replace host SSH without inventory awareness.

## hq-host `~/.ssh/config` pattern

IdentityFile is always `~/.ssh/oaw-access`. Alias → HostName rows come from inventory + binding peers, e.g.:

```
Host <inventory-alias>
    HostName <inventory-ip>
    User agent1
    IdentityFile ~/.ssh/oaw-access
    IdentitiesOnly yes
    StrictHostKeyChecking accept-new
```

## Service endpoints (shape only)

| Service | Shape | Authority for address |
|---------|-------|------------------------|
| LiteLLM | OpenAI-compatible `:4000/v1` on inference gateway host | Inventory row `gateway-host`; binding `inference.baseUrl` |
| OpenBao | HTTPS loopback `:8200` on hq-host only | Inventory + `hq/hq-tools/secrets/` |
| OpenClaw gateway | Loopback `:18789`; Caddy TLS on host IP when adapter enables it | Bindings `openclaw` / `hostProvision` |
| Local Ollama (gateway host) | Loopback `:11434` | Live host / LiteLLM catalog in `hq/hq-tools/secrets/` |
| GPU Ollama (optional) | Separate GPU host `:11434` | LiteLLM catalog backends (ops secrets), not this tree |
