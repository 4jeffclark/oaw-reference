# ChatGPT OAuth layout (gateway-host) — recovery note

Secret-free. Full operator procedure: `hq/hq-tools/secrets/CHATGPT-OAUTH.md` + `hq/hq-tools/secrets/chatgpt-oauth-login.sh`.

## Paths

| Path | Role |
|------|------|
| `CHATGPT_TOKEN_DIR=/home/agent1/.config/litellm/chatgpt` | Set in `litellm.service` Environment |
| `~/.config/litellm/chatgpt/auth.json` | OAuth access + refresh tokens (**never git**) |
| `/home/agent1/chatgpt-oauth-login.sh` | Interactive device-code re-login (repo mirror under `hq/hq-tools/secrets/`) |
| Catalog `chatgpt/*` routes | In `hq/hq-tools/secrets/litellm_config.commercial.example.yaml` (specialty; not in `oaw/commission`) |

Permissions: token dir `700`, `auth.json` `600`.

## Startup rule

If `chatgpt/*` is in the catalog and `auth.json` is missing/expired, LiteLLM can **block systemd startup** waiting for a device code (port 4000 never opens). Re-auth **before** restart, or temporarily remove chatgpt routes from the catalog.

## Re-auth (summary)

```bash
bash /home/agent1/chatgpt-oauth-login.sh
chmod 600 ~/.config/litellm/chatgpt/auth.json
sudo systemctl restart litellm
```

Not OpenBao-synced — host-local only.
