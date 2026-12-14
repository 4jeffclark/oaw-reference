# mvp5-hqops

HQ operations seat archetype (issued Cursor seat). Spiral-id — not Alfred.

**Product definition:** [Open-Agent-Workbench-Product-Documentation.md](https://github.com/4jeffclark/openagentworkbench/blob/main/docs/Open-Agent-Workbench-Product-Documentation.md) — Architecture → Placement; Implementation → Forge / Cursor adapter.

| Artifact | Role |
|----------|------|
| `forged-agent.json` | Thin HQ-ops forge v0.4.0 + allowed placement `mvp5-hqops-customer-issued-degraded-seat` (composed from `tfy-employee` + `tfy-hqops`) |

Issue/claim: `hq/hq-tools/control-plane/deploy/bin/issue-cursor-seat.py`, `hq/hq-tools/runtime-adapters/cursor/bin/claim-kit.py`.
