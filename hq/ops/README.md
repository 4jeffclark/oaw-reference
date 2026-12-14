# hq/ops

HQ **workspace** — live work product, not implementation. No secrets vault here. CLIs live under `hq/hq-tools/`.

**Product definition:** [Open-Agent-Workbench-Product-Documentation.md](https://github.com/4jeffclark/openagentworkbench/blob/main/docs/Open-Agent-Workbench-Product-Documentation.md) — Implementation → HQ.

| Path | Role |
|------|------|
| `compute/` | `compute-inventory.csv` — humans add/retire rows |
| `lineage/` | Deploy / issue / mediation receipts (gitignored) |
| `runtime/` | Adapter staging, receipts, issued kits (gitignored) |
| `health-checks/` | Interview / model-matrix **reports** |
| `agent-requests/`, `agent-field-requests/`, `slack-field-requests/`, `agents-field/`, `field-agent-registry/`, `dashboards/`, `request-status-model/` | **Not Implemented.** stubs |

Lineage and runtime outputs are written by hq-tools CLIs; do not author them by hand.
