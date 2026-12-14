# Cursor Issued Seat  ·  Ops Cheat Sheet

OAW issued-seat runtime  ·  MVP5 Track C  ·  compiled Sep 2026  ·  aligned to claim-kit / publish-kit impl

**Mental model:** Cursor is **issued**, not managed-field. HQ does not SSH-materialize a TFY LXC. Flow: mediate placement → **issue commission kit** → content-hash / publish lock → human **claims** kit into a **vanilla** Cursor project. Kits carry **secret refs only**. `claim-kit.py` copies projections/refs and writes a receipt with `secretInject: claim_time_pending` — secret **values** are injected **out of band** (not by claim-kit). No HQ `commissionDialogue` — prove is human-guided.

## 1. When to use

| Axis | Token (hqops) |
|------|----------------|
| infrastructure-tenancy | `customer-tenant` (typical issued) |
| hq-operability | `issued` |
| ux-presence | `seat` |
| Archetype | `mvp5-hqops` (`tfy-hqops` cast) — not mvp3 managed field |

Runtime is **not** a placement axis — Cursor is the adapter that supports `issued`.

## 2. Key paths

| Path | Role |
|------|------|
| `hq/ops/runtime/cursor/kits/` | Staged kits (gitignored) |
| Kit: `lock.json`, `projections/`, `CLAIM.md`, `secret-refs.json`, `prove/` | Commission package |
| Target `.teamfoundry/claim-receipt.json` | Claim receipt (`claim_time_pending`) |
| `hq/hq-tools/deployment-providers/git-kit-issued/` | Publish provider |

## 3. Secrets that will ruin your weekend

| Item | Rule |
|------|------|
| Secret **values** in kit | Never — refs only (`secret-refs.json`) |
| Expecting `claim-kit.py` to inject secrets | It does **not** — receipt notes out-of-band inject |
| `OAW_GITHUB_TOKEN` / `GITHUB_TOKEN` | Env at GitHub publish execute time; not in repo |
| Claiming into TFY monorepo | Refuses overlay (≥2 markers) unless `--allow-monorepo-overlay` |

## 4. CLI

```bash
# Orchestrate: mediate → kit → lock → lineage
python hq/hq-tools/control-plane/deploy/bin/issue-cursor-seat.py \
  --request hq/hq-tools/control-plane/placement/examples/deployment-request.mvp5-hqops-cursor.json \
  --bindings hq/hq-tools/runtime-adapters/cursor/bindings/hqops.claim.example.json \
  --local-git-commit
# optional GitHub: --publish-github --repo-url <url> [--execute-github]

python hq/hq-tools/runtime-adapters/cursor/bin/validate-kit.py --kit <kit-dir>

# Claim into a vanilla Cursor project (not this monorepo)
python hq/hq-tools/runtime-adapters/cursor/bin/claim-kit.py \
  --kit <kit-dir> --target /path/to/vanilla-project

# Publish provider (dry-run unless --execute)
python hq/hq-tools/deployment-providers/git-kit-issued/bin/publish-kit.py \
  --kit <kit-dir> \
  [--local-git-commit] \
  [--publish-github --repo-url <url> [--execute]]
```

Flag names: orchestrator uses **`--execute-github`**; `publish-kit.py` uses **`--execute`**.

Actions: `commission-kit-validate.yml`, `commission-kit-publish.yml`.

Self-check: `python hq/hq-tools/control-plane/deploy/examples/selfcheck-track-c.py`

## 5. Health / prove

| Check | How |
|-------|-----|
| Kit integrity | `validate-kit.py` |
| Human prove | Kit `prove/HUMAN-GUIDED-SMOKE.md` |
| Mediation | Exit `2` = incompatible axes / adapter |
| After claim | Receipt `secretInject=claim_time_pending`; finish secrets out of band |

No adapter `commission-smoke` verb for Cursor.

## 6. On-call runbook (short)

| Symptom | Look at |
|---------|---------|
| Mediate incompatible | Placement axes vs mvp5-hqops allowedPlacements; Cursor `issued` only |
| Claim refused | Target looks like TFY monorepo; use vanilla project |
| Missing lock.json | Issue/publish incomplete |
| Secrets missing after claim | Expected until out-of-band inject; check `secret-refs.json` + receipt notes |
| Publish fails | Token env; `publish-kit --execute` vs orchestrator `--execute-github` |

**Incident packet:** deployment-request id, mediation result, kit `lock.json` hash, claim target path (no tokens).

## 7. Hierarchy to remember

Cast `tfy-hqops` → forged `mvp5-hqops` → deployment-request → issue kit → publish lock → human claim → **out-of-band secrets** → seat. Managed OpenClaw/Hermes is a different operability lane.

**Sources:** `hq/hq-tools/runtime-adapters/cursor/bin/claim-kit.py`, `hq/hq-tools/deployment-providers/git-kit-issued/bin/publish-kit.py`, `hq/hq-tools/control-plane/deploy/bin/issue-cursor-seat.py`; `hq/hq-tools/control-plane/deploy/README.md`.
