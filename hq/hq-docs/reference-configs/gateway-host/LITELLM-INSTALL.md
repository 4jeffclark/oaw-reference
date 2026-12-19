# LiteLLM install pin (gateway-host) — recovery note

## Runtime

| Item | Value |
|------|-------|
| Venv | `/home/agent1/litellm-venv` |
| Binary | `/home/agent1/litellm-venv/bin/litellm` |
| Reported version at capture | **1.95.0** |
| Config | `/home/agent1/litellm_config.yaml` |
| Env file | `/home/agent1/litellm.env` (OpenBao-synced commercial keys) |

Unit: [`litellm.service`](./litellm.service) — `User=agent1`, `--host 0.0.0.0 --port 4000`.

## Patched install (ChatGPT streaming)

PyPI **1.93.0** broke non-stream Chat Completions for `chatgpt/gpt-5.4` (empty `output: []` on Codex SSE). Sandbox mitigation: install the open PR branch into the venv (reports as 1.95.0):

```bash
/home/agent1/litellm-venv/bin/pip install --upgrade \
  'git+https://github.com/crognlie/litellm.git@fix_chatgpt_streaming_empty_output'
sudo systemctl restart litellm
```

Keep `auth.json` across upgrades. Prefer this patched build until a PyPI release includes the fix. Detail: `hq/hq-tools/secrets/CHATGPT-OAUTH.md`.

## Smoke

Repo script: `hq/hq-tools/secrets/smoke-litellm-models.sh` (operator copy often `~/smoke-litellm-models.sh`).

```bash
bash ~/smoke-litellm-models.sh
# or INCLUDE_DISCRETE=1 bash ~/smoke-litellm-models.sh
```
