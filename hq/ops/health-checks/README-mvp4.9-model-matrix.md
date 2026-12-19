# MVP4.9 model-matrix interview — operator notes

**Product definition:** [Open-Agent-Workbench-Product-Documentation.md](https://github.com/4jeffclark/openagentworkbench/blob/main/docs/Open-Agent-Workbench-Product-Documentation.md) — Implementation → HQ → Inference Catalog / Health Checks.

Operator runner (hq-host):

```bash
bash hq/hq-tools/control-plane/run-model-matrix-interview.sh
# subset:
MODELS='chatgpt/gpt-5.4 ollama/gemma4:12b' bash hq/hq-tools/control-plane/run-model-matrix-interview.sh
# skip git push:
PUSH_ORIGIN=0 bash hq/hq-tools/control-plane/run-model-matrix-interview.sh
```

For each catalog model the runner pins both live bindings `inference.modelId`, rematerializes agent-host-01 + runtime-01 (skip install/connectivity/host/device), runs `interview-agents` markers+foundation, then restores bindings to Kimi.

## Output (single file)

One stamped pair under `hq/ops/health-checks/`:

- `model-matrix-baseline-comparative-v1-YYYYMMDDTHHMMSSZ.md`
- `model-matrix-baseline-comparative-v1-YYYYMMDDTHHMMSSZ.json`

Markdown layout: **Summary** first, then full per-model transcripts. Scratch reports stay under `/tmp/mvp49-matrix-<stamp>/`.

## Git push

Default `PUSH_ORIGIN=1`: commits **only** the combined MD+JSON and pushes to `origin`. Live bindings are never staged.

## Baseline

Old per-model receipts were cleared; the next combined `model-matrix-…` run is the tracked baseline. `ollama/llama3.2:3b` is plumbing/smoke-only.

LiteLLM host smoke (gateway-host): `~/smoke-litellm-models.sh` (expect PASS=6).
