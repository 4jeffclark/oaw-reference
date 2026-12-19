# Foundry → Forge  ·  Authoring Cheat Sheet

Semantic factory (not daemons)  ·  compiled Sep 2026  ·  secret-free by law

**Mental model:** **Foundry** curates agent-agnostic **casts** (and future inventories). **Forge** composes them into a named, runtime-neutral **Forged Agent Definition**. HQ bindings + adapters enact hosts, models, and secrets. If it has a hostname, LiteLLM id, OpenBao path, or API key, it does **not** belong in Foundry/Forge.

## 1. Trees

| Tree | Holds |
|------|--------|
| `foundry/ops/casts/` | e.g. `oaw-employee-cast.json`, `oaw-hqops-cast.json` |
| `foundry/schemas/cast.schema.json` | Cast schema |
| `forge/ops/agents-forged/<id>/` | `forged-agent.json`, `commission-suite.json` |
| `forge/schemas/forged-agent-definition.schema.json` | Forged schema (`0.4.0`) |
| `forge/schemas/placement-vocabulary.json` | Shared placement tokens |
| `forge/bin/snapshot-forged.py` | Snapshot helper |

Published inventory packages under `foundry/ops/inventories/`: **Not Implemented** (inline on cast/forge today).

## 2. What each layer may declare

| Layer | May | Must not |
|-------|-----|----------|
| Cast | Role behavior, intelligence intent, connectivity **classes**, optional placement constraints | Agent names, hosts, live model ids, protocols, OpenBao paths, secrets |
| Forged | Identity, context, intelligence, connectivity, compatibility, `allowedPlacements` / `forbiddenPlacements`, instance-state outline | Same forbidden list; runtime file contracts |
| HQ bindings | Host, SSH, OpenBao, LiteLLM `baseUrl`/`modelId`, adapter knobs | Secret **values** (refs/paths only) |

## 3. Sandbox archetypes / cast versions

| Id | Role |
|----|------|
| `baseline` | Managed field dual-runtime baseline (OpenClaw + Hermes) |
| `baseline-admin-stub` | Thin OpenClaw admin stub |
| `baseline-employee-stub` | Thin OpenClaw employee stub |
| `hqops` | Issued Cursor seat lineage |

| Cast | Package `version` |
|------|-------------------|
| `oaw-employee` | `0.3.0` |
| `oaw-hqops` | `0.1.0` |

Forged schema const: `schemaVersion` **`0.4.0`**. Cast schema has **no** `schemaVersion` const (package `version` only).

Do not name forged sandbox agents Alfred until MVP6 Gate B. Prefer spiral ids.

## 4. Operator commands

```bash
# Placement license check
python hq/hq-tools/control-plane/placement/bin/check-allowed-placements.py \
  --forged forge/ops/agents-forged/baseline/forged-agent.json

python hq/hq-tools/control-plane/placement/bin/check-allowed-placements.py \
  --forged forge/ops/agents-forged/hqops/forged-agent.json

# Optional snapshot
python forge/bin/snapshot-forged.py baseline
```

Automated compose / conflict engine: **Not Implemented** — hand-author schema-conformant JSON.

Commission suite is forge-adjacent; adapters run it. Smoke marker lives on forged `context.smokeMarker`.

## 5. Placement reminder

Allowed placements must satisfy cast `placement.allowed*` intersection (or record `provenance.placementOverride`). Runtime (OpenClaw/Hermes/Cursor) is chosen by HQ for axes the adapter **supports** — not hard-coded in forge rows.

## 6. On-call / review checklist

| Smell | Fix |
|-------|-----|
| Host or `192.168…` in cast/forge | Move to bindings |
| `oaw/commission` or provider URL in forge | Binding `inference` |
| OpenBao path in cast | HQ only |
| Agent display name in Foundry cast | Names start at Forge |
| allowedPlacements violate cast constraints | Override with provenance or fix cast |
| Editing live `openclaw.json` / Hermes profile as “source” | Rematerialize from forge+bindings |

## 7. Hierarchy to remember

Inventories (future) → Casts (Foundry) → Forged archetype (Forge) → Instance + bindings (HQ) → Adapter materialize / kit claim.

**Sources:** `foundry/README.md`, `forge/README.md`, `forge/ops/agents-forged/README.md`; product Overview Core Systems + Implementation Foundry/Forge; AGENTS.md.
