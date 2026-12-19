# Casts

Agent-agnostic Foundry material. Foundry does **not** assign agent names.

**Product definition:** [Open-Agent-Workbench-Product-Documentation.md](https://github.com/4jeffclark/openagentworkbench/blob/main/docs/Open-Agent-Workbench-Product-Documentation.md) — Implementation → Foundry → Casts; Architecture → Placement.

| Cast | Path | Placement |
|------|------|-----------|
| `oaw-employee` | `oaw-employee-cast.json` | Unconstrained (omitted) — composes into managed or issued archetypes |
| `oaw-hqops` | `oaw-hqops-cast.json` | `issued` + `customer-tenant` + `seat` |

Schema: `foundry/schemas/cast.schema.json`.
