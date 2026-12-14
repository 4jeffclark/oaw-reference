# HQ health checks — operator notes

**Product definition:** [Open-Agent-Workbench-Product-Documentation.md](https://github.com/4jeffclark/openagentworkbench/blob/main/docs/Open-Agent-Workbench-Product-Documentation.md) — Implementation → HQ → Health Checks and Comparative Evidence.

Read-only supporting-infra check (no field runtimes): [`infra/README.md`](infra/README.md).

Receipts that are not runtime-adapter-specific evidence packages land here.

## interview-agents

```bash
cd ~/src/teamfoundry.ai

python3 hq/hq-tools/runtime-adapters/shared/bin/interview-agents.py \
  --forged forge/ops/agents-forged/mvp3/forged-agent.json \
  --agent openclaw:oc05=hq/hq-tools/runtime-adapters/openclaw/bindings/hq-01.local.oc05.mvp3.json \
  --agent hermes:hermes01=hq/hq-tools/runtime-adapters/hermes/bindings/hq-01.local.hermes01.mvp3.json \
  --include-host oc05,hermes01 \
  --tier markers --tier foundation
```

Default: `interview-agents-<scriptId>-YYYYMMDDTHHMMSSZ.md` (+ `.json`) in this folder.

## Model matrix

See `README-mvp4.9-model-matrix.md` and `hq/hq-tools/control-plane/run-model-matrix-interview.sh`. Reports land here; the runner lives under hq-tools.
