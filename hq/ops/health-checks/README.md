# HQ health checks — operator notes

**Product definition:** [Open-Agent-Workbench-Product-Documentation.md](https://github.com/4jeffclark/openagentworkbench/blob/main/docs/Open-Agent-Workbench-Product-Documentation.md) — Implementation → HQ → Health Checks and Comparative Evidence.

Read-only supporting-infra check (no field runtimes): [`infra/README.md`](infra/README.md).

Receipts that are not runtime-adapter-specific evidence packages land here.

## interview-agents

```bash
export OAW_OS_ROOT=/path/to/openagentworkbench
export OAW_INSTANCE_ROOT=/path/to/oaw-reference
cd "$OAW_INSTANCE_ROOT"

python3 "$OAW_OS_ROOT/hq/hq-tools/runtime-adapters/shared/bin/interview-agents.py" \
  --forged forge/ops/agents-forged/baseline/forged-agent.json \
  --agent openclaw:agent-host-01=hq/hq-tools/runtime-adapters/openclaw/bindings/hq-host.local.agent-host-01.baseline.json \
  --agent hermes:runtime-01=hq/hq-tools/runtime-adapters/hermes/bindings/hq-host.local.runtime-01.baseline.json \
  --include-host agent-host-01,runtime-01 \
  --tier markers --tier foundation
```

Default: `interview-agents-<scriptId>-YYYYMMDDTHHMMSSZ.md` (+ `.json`) in this folder.

## Model matrix

See `README-mvp4.9-model-matrix.md` and `hq/hq-tools/control-plane/run-model-matrix-interview.sh`. Reports land here; the runner lives under hq-tools.
