# HQ Ops  ·  Sysadmin Cheat Sheet

Inventory · placement · deploy · SSH  ·  compiled Sep 2026  ·  agents must not create/destroy compute

**Mental model:** HQ ops is the **orchestration layer** on a workstation or hq-host checkout. It assumes **preprovisioned** LXC rows, mediates placement, invokes runtime adapters or issued-seat kits, and writes lineage. Hypervisor create/destroy is **Release R2.6** — not freestyle. Secrets stay in OpenBao; inventory and lineage stay secret-free.

## 1. Trees that matter

| Tree | Role |
|------|------|
| `hq/ops/compute/` | `compute-inventory.csv` — host IPs, slots, status |
| `hq/hq-tools/control-plane/placement/` | mediate, check-allowed-placements, deployment-request examples |
| `hq/hq-tools/control-plane/deploy/` | `deploy-managed-field.py`, `issue-cursor-seat.py` |
| `hq/ops/lineage/` | Deploy / issue lineage receipts (gitignored) |
| `hq/hq-tools/secrets/` | OpenBao helpers + LiteLLM mirrors |
| `hq/ops/health-checks/` | Interview / model-matrix **reports** |
| `hq/hq-tools/deployment-providers/` | `managed-infra`, `git-kit-issued` |
| `hq/hq-tools/runtime-adapters/` | openclaw, hermes, cursor |
| `hq/hq-docs/reference-configs/` | Host **footprints** only (units/install) |

## 2. SSH conventions

| Item | Value |
|------|--------|
| Identity | `~/.ssh/oaw-access` (ed25519) |
| authorized_keys comment | `oaw-access@example.invalid` |
| Field user | `agent1` |
| Alias → IP | **Inventory** + binding `connectivityEnactment.peers` (not a second IP table in docs) |

```text
Host <alias>
    HostName <inventory-ip>
    User agent1
    IdentityFile ~/.ssh/oaw-access
    IdentitiesOnly yes
    StrictHostKeyChecking accept-new
```

Private keys: OpenBao `secret/oaw/ssh/ops` — never git. See `hq/hq-docs/reference-configs/SHARED-SSH-NETWORK.md`.

## 3. Compute inventory

```bash
python hq/hq-tools/deployment-providers/managed-infra/bin/inventory-host.py list
python hq/hq-tools/deployment-providers/managed-infra/bin/inventory-host.py assume ...
python hq/hq-tools/deployment-providers/managed-infra/bin/inventory-host.py set-status ...
python hq/hq-tools/deployment-providers/managed-infra/bin/inventory-host.py set-slot ...
```

Humans **add/retire** inventory rows for preprovisioned LXC. Automation may maintain status/slots only.

**Do not:** create/destroy/rollback VMs from agents; treat soft `~/.openclaw` wipe as greenfield when operator chose template restore.

## 4. Placement

```bash
python hq/hq-tools/control-plane/placement/bin/mediate.py \
  --forged forge/ops/agents-forged/baseline/forged-agent.json \
  --row <allowed-or-forbidden-rowId> \
  --adapter hq/hq-tools/runtime-adapters/openclaw/adapter.yaml \
  --provider hq/hq-tools/deployment-providers/managed-infra/provider.json

python hq/hq-tools/control-plane/placement/bin/check-allowed-placements.py \
  --forged forge/ops/agents-forged/hqops/forged-agent.json
python hq/hq-tools/control-plane/placement/examples/selfcheck.py
```

Required mediate args: `--forged --row --adapter --provider` (optional `--out`). Axes: infrastructure-tenancy · hq-operability · capability-fidelity · ux-presence. **Runtime is not an axis.** Exit `2` = incompatible.

Examples: `hq/hq-tools/control-plane/placement/examples/deployment-request.baseline-field-*.json`, `deployment-request.hqops-cursor.json`.

## 5. Deploy

**Track B — managed field** (OpenClaw / Hermes):

```bash
python hq/hq-tools/control-plane/deploy/bin/deploy-managed-field.py \
  --request hq/hq-tools/control-plane/placement/examples/deployment-request.baseline-field-openclaw.json \
  --bindings hq/hq-tools/runtime-adapters/openclaw/bindings/hq-host.local.agent-host-01.baseline.example.json \
  --hostname agent-host-01 \
  --dry-run

python hq/hq-tools/control-plane/deploy/bin/deploy-managed-field.py \
  --request hq/hq-tools/control-plane/placement/examples/deployment-request.baseline-field-hermes.json \
  --bindings hq/hq-tools/runtime-adapters/hermes/bindings/hq-host.local.runtime-01.baseline.example.json \
  --hostname runtime-01 \
  --dry-run
```

**Track C — issued seat:**

```bash
python hq/hq-tools/control-plane/deploy/bin/issue-cursor-seat.py \
  --request hq/hq-tools/control-plane/placement/examples/deployment-request.hqops-cursor.json \
  --bindings hq/hq-tools/runtime-adapters/cursor/bindings/hqops.claim.example.json \
  --local-git-commit
# GitHub publish: --publish-github --repo-url <url> [--execute-github]
```

Lineage: `hq/ops/lineage/` (gitignored). Selfchecks: `hq/hq-tools/control-plane/deploy/examples/selfcheck.py`, `selfcheck-track-c.py`.

Prerequisite for managed materialize: OpenBao **unsealed** on hq-host.

## 6. Health / interviews

| Check | Command / path |
|-------|----------------|
| Placement | `hq/hq-tools/control-plane/placement/examples/selfcheck.py` |
| Deploy B/C | deploy `examples/selfcheck*.py` |
| LiteLLM | `hq/hq-tools/secrets/smoke-litellm-models.sh` |
| Comparative interview | adapter `interview-agents` / `hq/ops/health-checks/` |

Dual-runtime evidence needs **guided human comparative interviews**, not suite receipts alone.

## 7. On-call runbook (short)

| Symptom | Look at |
|---------|---------|
| Assume fails | Inventory row missing / wrong status |
| Deploy then SSH fail | OpenBao sealed; bindings viaSsh |
| Mediate exit 2 | Axes vs forged allowedPlacements vs adapter supported |
| Wrong host | `--hostname` vs inventory alias |
| “Agent created a VM” | Stop — compute is operator-only; revert process |

**Incident packet:** request JSON id, mediation result, inventory row, adapter receipt, OpenBao sealed?, no secrets.

## 8. Hierarchy to remember

Inventory (hosts) → placement mediate → deploy provider → adapter or kit → lineage. Foundry/Forge stay upstream of bindings.

**Sources:** `hq/README.md`, `hq/hq-tools/README.md`, `hq/ops/README.md`; product Implementation → Compute Inventory / Placement / Deployment providers; AGENTS.md compute rule.
