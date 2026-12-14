> **Pending vocabulary review.** Ported from a historical branch for context
> only. Identifiers in this document are **not** product law. Do not apply
> UCAP, ingots, or Catalog → Bench → Operations as current names.

# MVP5 temporary test plan

**Status:** Temporary operator checklist — not normative product law.  
**Spiral:** MVP5 Tracks A–C (COMPLETE on `main` as of 2026-07-30) + **MVP5.16 gateway HA** (COMPLETE 2026-09-05).  
**Normative refs:** [`TeamFoundry-Product-Documentation.md`](./TeamFoundry-Product-Documentation.md), [`TeamFoundry-Product-Roadmap.md`](./TeamFoundry-Product-Roadmap.md).

Two complete passes over the same HQ surface. Nothing is proven by wrapper selfchecks, summarized “exit 0,” or nested work that nobody inspects.

| Pass | Who executes | What you see |
|------|----------------|--------------|
| **1 — Simulation** | **Jeff + Grok Bot (Dev)** paired session: Grok Bot pastes Exec / Implementation Background and co-inspects; Jeff runs CLIs on hq-01 / oc-model-01 / workstation and pastes full stdout | Every CLI the HQ agent would make, paste-ready. Stdout and artifacts inspected before the next call. |
| **2 — HQ agent** | Jeff in **Cursor IDE** with claimed **mvp5-hqops** seat (vanilla project A) on live TFY infra | Same coverage as **natural-language requests**. The agent must still make the Pass 1 HQ calls (visible in its tool transcript) and leave the same inspectable artifacts. |

Pass 1 **produces** the issued mvp5-hqops seat used in Pass 2. Pass 2 **repeats** field/gateway/issue work after the human operator restores or provisions compute (agents do not create/destroy LXC).

Delete or fold this file into product-doc Implementation appendices when MVP5 exit evidence is archived.

---

## How to use this file

### Agent pairing

Two-pass certify uses different pairing surfaces:

- **Pass 1 home = Grok Bot chat** (not Cursor IDE coding agent, not monorepo Cursor chat as the pairing surface).
  - **Roles:** Grok Bot = step coach (pastes Exec blocks and Implementation Background, helps judge Inspect against named fields, tracks evidence paths, holds vocab context from mvp5-vocabandcertify). Jeff = operator (runs commands on stated hosts, pastes transcripts, gates live steps, records pass/fail).
  - Cloud coding agents implement packages 5.18–5.21 on the branch; they do **not** substitute for Pass 1 pairing.

- **Pass 2 home = Cursor IDE** with claimed mvp5-hqops project (vanilla project A); Grok Bot is **not** the Pass 2 executor (optional debrief only).
  - Cloud coding agents do **not** substitute for Pass 2 HQ-ops seat.

### Discipline (both passes)

Each step is four visible parts. Do not skip inspect.

1. **Implementation Background** — what this HQ piece is (primer; we built it in MVP3–5.16).
2. **Exec** — the HQ CLI (Pass 1: you paste it) or the NL request (Pass 2: you paste it into mvp5-hqops).
3. **Inspect** — read **full stdout** and the written file. Named fields below. Secrets scan.
4. **Judge** — operator yes/no against that inspection. Record stamp/path in `evidence/mvp5/`.

**Do not** use `hq/hq-tools/control-plane/*/examples/selfcheck*.py` as the proof. Those scripts wrap HQ CLIs and print `PASS`. They may remain as CI/dev harnesses; they are out of this plan.

**Do not** treat GitHub Actions as a substitute for the HQ publish CLI. Optional duplicate only, with its own log inspection.

**Do not** freestyle create/destroy LXC. Inventory hosts are human-preprovisioned. Agents must not provision compute.

### Orchestrators vs nested calls

HQ orchestrators (**`hq-push-forged.py`** aka `deploy-managed-field.py`, **`hq-issue-ucap.py`** aka `issue-cursor-seat.py`) are in-scope — they are the Track B/C tools. They also nest other HQ work (mediate, assume, `materialize-all`, kit render/publish).

Pass 1 still **runs the nested CLIs in the open** when those CLIs have their own inspectable results (**`hq-mediate-placement.py`** aka `mediate.py`, `check-allowed-placements.py`, `inventory-host.py`, `commission-smoke`, `commission-suite`, **`validate-ucap.py`** aka `validate-kit.py`, **`human-claim-ucap.py`** aka `claim-kit.py`). Live `materialize-all` stdout is kept as a transcript, then smoke/suite are **re-run** so those receipts are not only nested inside the orchestrator.

### Session protocol — Pass 1

Work from Grok Bot paired session. One step id at a time (`P1-A1`, `P1-B2`, …):

1. Grok Bot pastes the **Exec** block (and may paste Implementation Background as context).
2. Jeff runs it on the stated host, pastes **full stdout/stderr** (redact secrets if any appear — they should not).
3. Grok Bot and Jeff inspect together against the **Inspect** list; record path/stamp; then the next call.

Do not batch unrelated steps. Dry-run before live. Live field steps are operator-gated.

### Session protocol — Pass 2

After Pass 1 Track C claim and human compute restore (see [Pass 2 gate](#pass-2-gate)), Jeff returns to IDE:

1. Open the **claimed vanilla Cursor project** (mvp5-hqops). Not this monorepo.
2. Paste one **Ask** block per step.
3. The agent must **show the HQ CLIs it ran** (command + stdout), not a paraphrase and not a selfcheck wrapper.
4. Inspect the **same artifacts** as the matching Pass 1 step.
5. If the agent skips a HQ call, hides stdout, or uses `selfcheck.py` / raw host chat as a substitute for HQ smoke/suite — fail the step and retry with an explicit “use the HQ CLI” follow-up.

### Where commands run

| Location | Used for |
|----------|----------|
| **hq-01** repo root (`~/src/teamfoundry.ai` or equivalent) | Placement, inventory, deploy, issue, adapter smoke/suite, OpenBao sync |
| **oc-model-01** | LiteLLM smoke + liveliness |
| **Operator workstation** | **`human-claim-ucap.py`** (aka `claim-kit.py`) into a vanilla Cursor project; Pass 2 chat |

Live field materialize expects gitignored local bindings copied from examples:

- `hq/hq-tools/runtime-adapters/openclaw/bindings/hq-01.local.oc05.mvp3.json`
- `hq/hq-tools/runtime-adapters/hermes/bindings/hq-01.local.hermes01.mvp3.json`

Dry-run may use the checked-in `*.example.json` files. If live bindings are missing, copy the example and keep the copy gitignored.

Python 3.12+ with PyYAML (adapter YAML load).

---

## 0. Preconditions (both passes)

**Implementation Background:** Foundry authors casts; Forge composes a runtime-neutral forged archetype (`mvp3` field employee, `mvp5-hqops` issued seat). HQ selects a placement row, a runtime adapter (OpenClaw / Hermes / Cursor), and a deployment provider (`teamfoundry-infra` for hq-push-forged / managed hosts, `git-kit-issued` for human-claim-ucap seats). Adapters materialize files and prove commission; they do not create VMs. **UCAP** (User-Commissioned Agent Pack) is the customer-facing payload name for user-commissioned handoff; "kit" / "commission kit" in this test plan refer to UCAPs. Single-file `.tgz` archive is primary transmission. LiteLLM on `oc-model-01` is the only model gateway field agents should call.

- Repo at or after Track A `d408a70`, Track B `7601cc1`, Track C `0bb2e96`, plus MVP5.16 (`f5c8202` or later).
- OpenBao unsealed on hq-01 before live materialize or LiteLLM catalog sync.
- Secrets never committed. GitHub push (optional) needs injected `OAW_GITHUB_TOKEN` or `GITHUB_TOKEN`.
- Field commission binds **`tfy/commission`**. Do not rely on OpenClaw `models[]` / Hermes client fallbacks for dead-backend skip.
- Catalog order for that virtual: **GPU qwen → Kimi → Grok** (local llama is **not** in `tfy/commission`).

| Host / target | Role |
|---------------|------|
| `oc-model-01` | LiteLLM gateway |
| `oc05` | OpenClaw no-regression baseline |
| `hermes01` | Hermes no-regression baseline |
| Vanilla Cursor project A | Pass 1 claim target → Pass 2 operator seat |
| Vanilla Cursor project B | Pass 2 re-claim target (not the monorepo, not project A overlay) |

CLI exit **2** from **`hq-mediate-placement.py`** (aka `mediate.py`) / `check-allowed-placements.py` / **`validate-ucap.py`** (aka `validate-kit.py`) / **`human-claim-ucap.py`** (aka `claim-kit.py` on monorepo) is often the **expected** failure mode — inspect JSON/stderr; do not treat every non-zero as a botched command.

---

## Pass 1 — Human simulation (paired with Grok Bot)

**Implementation Background:** This pass is Jeff + Grok Bot paired: every CLI an mvp5-hqops operator-agent should invoke, in the open. Tools live under `hq/hq-tools/control-plane/placement`, `hq/hq-tools/control-plane/deploy`, `hq/hq-tools/deployment-providers`, `hq/hq-tools/runtime-adapters`, and `hq/hq-tools/secrets`. You inspect JSON/receipts the same way you will inspect the agent’s transcripts in Pass 2.

Paste-friendly. Matching Pass 2 Ask ids use the same suffix (`A1`, `B2`, …).

### P1-GW — LiteLLM gateway HA

**Implementation Background:** OpenClaw and Hermes do not hold provider API keys or failover lists for commission. HQ bindings name a LiteLLM model id; the runtime talks to `oc-model-01:4000`. MVP5.16 added **virtual** ids: `tfy/commission` (field pin) is an ordered pool **GPU qwen → Kimi → Grok** with router retries and background health. Local llama is a discrete/plumbing route (`tfy/smoke-local`), not a commission backend. Commercial keys live in OpenBao on hq-01 and are synced onto the gateway host; the checked-in YAML is a no-secret catalog mirror.

Required before live field rematerialize. Skip catalog sync if oc-model-01 already matches the checked-in mirror and keys are present.

#### P1-GW0 — Catalog sync (hq-01, only if needed)

**Implementation Background:** `openbao-sync-litellm-commercial.sh` is the HQ secrets helper: AppRole login on hq-01, fetch Kimi/xAI (etc.) from OpenBao KV, write `litellm.env` on oc-model-01, and push `litellm_config.commercial.example.yaml`. It must never print secret values. ChatGPT OAuth is a separate host-local flow, not this sync.

**Exec**

```bash
bash hq/hq-tools/secrets/openbao-sync-litellm-commercial.sh
```

**Inspect:** script completes without printing secret values; remote config updated; restart LiteLLM on oc-model-01 if the script does not already. Repo mirror: `hq/hq-tools/secrets/litellm_config.commercial.example.yaml`.

#### P1-GW1 — Virtual smoke (oc-model-01)

**Implementation Background:** `smoke-litellm-models.sh` (repo copy under `hq/hq-tools/secrets/`, usually `~/` on the gateway host) POSTs a short chat to required virtuals and scores an `ok` reply. `curl` liveliness/`/v1/models` are LiteLLM’s own health APIs — not a TeamFoundry adapter. `INCLUDE_DISCRETE=1` is the interview/matrix escape hatch; it is not the commission pin.

**Exec**

```bash
bash ~/smoke-litellm-models.sh
curl -sS -m 10 http://127.0.0.1:4000/health/liveliness
curl -sS -m 10 http://127.0.0.1:4000/v1/models
```

Optional discrete matrix (not the commission pin):

```bash
INCLUDE_DISCRETE=1 bash ~/smoke-litellm-models.sh
```

**Inspect:** `tfy/commission` and `tfy/smoke-local` chat succeed; liveliness alive; `/v1/models` lists the virtuals. GPU-down: `tfy/commission` must still complete (Kimi/Grok). Keep full smoke transcript.

---

### P1-A — Placement contracts

**Implementation Background:** Placement is the Forge↔HQ handshake (MVP5 Track A). Three axes: **infrastructure-tenancy** (`teamfoundry-tenant` vs `customer-tenant`), **hq-operability** (`managed` = HQ push + observed prove; `issued` = claim kit + human prove), **capability-fidelity** (`full` vs `approved-degradation`). Optional **ux-presence** label (`field` vs `seat`) is not a mediation axis. Runtime (OpenClaw/Hermes/Cursor) is an adapter choice, not an axis. Casts may constrain allowed/preferred tokens; the forged file’s `allowedPlacements` / `forbiddenPlacements` are authoritative. HQ **mediates** a selected row against adapter features and provider feasibility — no silent degradation outside a licensed row.

#### P1-A1 — Cast constraints (mvp3)

**Implementation Background:** `check-allowed-placements.py` loads the forged catalog and the casts listed in `provenance.casts`, then checks every allowed row against the cast intersection (`cast_constraints.py`). `mvp3` is the thin field-employee archetype composed from `tfy-employee` (placement-unconstrained baseline). Exit 2 means a row violates a cast unless `provenance.placementOverride` is set.

**Exec**

```bash
python3 hq/hq-tools/control-plane/placement/bin/check-allowed-placements.py \
  --forged forge/ops/agents-forged/mvp3/forged-agent.json \
  --out hq/ops/lineage/check-allowed-mvp3.json
```

**Inspect:** stdout + file `ok: true`. Exit 0. No `placementOverride` unless you intentionally documented one.

#### P1-A2 — Cast constraints (mvp5-hqops)

**Implementation Background:** Same CLI as A1 on `mvp5-hqops`: issued HQ-ops seat composed from `tfy-employee` + `tfy-hqops`. The hqops cast requires customer-tenant / issued / seat, so the allowed row is the degraded issued seat and managed field is forbidden.

**Exec**

```bash
python3 hq/hq-tools/control-plane/placement/bin/check-allowed-placements.py \
  --forged forge/ops/agents-forged/mvp5-hqops/forged-agent.json \
  --out hq/ops/lineage/check-allowed-mvp5-hqops.json
```

**Inspect:** `ok: true`. Provenance should resolve `tfy-employee` + `tfy-hqops` casts.

#### P1-A3 — Mediate field OpenClaw

**Implementation Background:** **`hq-mediate-placement.py`** (aka `mediate.py`) is the compatibility engine: one forged **placement row** × **adapter.yaml** (`operability.supported`, `featuresProvided`) × **provider.json** (tenancy, operability, sink). Outcomes: `compatible`, `compatible-with-approved-degradation`, `incompatible`. OpenClaw + `teamfoundry-infra` is the managed field path (push to a preprovisioned LXC, HQ-observed prove). mvp3 asks `anyOf` operator web UI or CLI; OpenClaw provides both.

**Exec**

```bash
python3 hq/hq-tools/control-plane/placement/bin/mediate.py \
  --forged forge/ops/agents-forged/mvp3/forged-agent.json \
  --row mvp3-teamfoundry-managed-full-field \
  --adapter hq/hq-tools/runtime-adapters/openclaw/adapter.yaml \
  --provider hq/hq-tools/deployment-providers/teamfoundry-infra/provider.json \
  --out hq/ops/lineage/mediate-mvp3-openclaw.json
```

**Inspect:** `outcome=compatible`; axes teamfoundry-tenant / managed / full / field. Exit 0.

#### P1-A4 — Mediate field Hermes

**Implementation Background:** Same row and provider as A3, Hermes adapter. Hermes is CLI/`doctor` (no OpenClaw Control UI). mvp3’s `anyOf` web|CLI is why this still returns `compatible` at `full` fidelity — not a silent degrade.

**Exec**

```bash
python3 hq/hq-tools/control-plane/placement/bin/mediate.py \
  --forged forge/ops/agents-forged/mvp3/forged-agent.json \
  --row mvp3-teamfoundry-managed-full-field \
  --adapter hq/hq-tools/runtime-adapters/hermes/adapter.yaml \
  --provider hq/hq-tools/deployment-providers/teamfoundry-infra/provider.json \
  --out hq/ops/lineage/mediate-mvp3-hermes.json
```

**Inspect:** `outcome=compatible` (CLI satisfies mvp3 `anyOf` web UI or CLI). Exit 0.

#### P1-A5 — Mediate issued Cursor hqops

**Implementation Background:** Cursor adapter is **issued-only** (`operability.supported: issued`). Sink is a commission kit, not SSH. Provider `git-kit-issued` publishes that kit. Cursor does not offer `scripted_chat` / HQ `commissionDialogue`; the allowed row licenses those as degradations, so the honest outcome is `compatible-with-approved-degradation`.

**Exec**

```bash
python3 hq/hq-tools/control-plane/placement/bin/mediate.py \
  --forged forge/ops/agents-forged/mvp5-hqops/forged-agent.json \
  --row mvp5-hqops-customer-issued-degraded-seat \
  --adapter hq/hq-tools/runtime-adapters/cursor/adapter.yaml \
  --provider hq/hq-tools/deployment-providers/git-kit-issued/provider.json \
  --out hq/ops/lineage/mediate-mvp5-hqops-cursor.json
```

**Inspect:** `outcome=compatible-with-approved-degradation`; axes customer-tenant / issued / approved-degradation / seat; `licensedDegradationsApplied` includes `scripted_chat`. Exit 0.

#### P1-A6 — Forbidden row (expect exit 2)

**Implementation Background:** `forbiddenPlacements` are not a fidelity token. **`hq-mediate-placement.py`** (aka `mediate.py`) always returns `incompatible` for a forbidden row id, even if some adapter could technically host it. mvp3 forbids the customer issued seat (that seat is `mvp5-hqops`). CLI exit 2 on `incompatible` is by design.

**Exec**

```bash
python3 hq/hq-tools/control-plane/placement/bin/mediate.py \
  --forged forge/ops/agents-forged/mvp3/forged-agent.json \
  --row mvp3-forbid-customer-issued-seat \
  --adapter hq/hq-tools/runtime-adapters/cursor/adapter.yaml \
  --provider hq/hq-tools/deployment-providers/git-kit-issued/provider.json \
  --out hq/ops/lineage/mediate-mvp3-forbid-issued.json
```

**Inspect:** process **exit 2**; JSON `outcome=incompatible`; reason cites forbidden placement. That exit is the pass signal.

---

### P1-B — Managed field

**Implementation Background:** Track B automates **managed** commissions onto **preprovisioned** hosts. Humans create LXC and add/retire rows in `hq/ops/compute/compute-inventory.csv`. Provider `teamfoundry-infra` only **assumes** a row (resolve IP, later status/slots). **`hq-push-forged.py`** (aka `deploy-managed-field.py`) is the HQ orchestrator: mediate → assume → merge `inference.litellmModelId` into bindings → `materialize-all` on the OpenClaw or Hermes adapter → write **lineage** (placement row, resolved axes, host, model id, receipt path — never secrets). Hypervisor create/destroy is Release R2.6.

#### P1-B1 — Inventory list

**Implementation Background:** `inventory-host.py list` reads the CSV and emits JSON. It is consult-only: no add/retire, no Proxmox.

**Exec**

```bash
python3 hq/hq-tools/deployment-providers/teamfoundry-infra/bin/inventory-host.py list
```

**Inspect:** JSON `count` and `hosts` match `hq/ops/compute/compute-inventory.csv`. Note oc05 and hermes01 rows. No rows added.

#### P1-B2 — Assume oc05

**Implementation Background:** `assume` looks up a hostname (or IP) in inventory and returns a host record with `mode=assume`. That is the MVP “we may use this box” handshake. It does not SSH, install a runtime, or change CSV.

**Exec**

```bash
python3 hq/hq-tools/deployment-providers/teamfoundry-infra/bin/inventory-host.py assume --hostname oc05
```

**Inspect:** `mode=assume`; hostname/IP match CSV. Read-only assume (no CSV rewrite).

#### P1-B3 — Assume hermes01

**Implementation Background:** Same assume CLI as B2 for the Hermes no-regression host. One inventory file, two runtimes — placement row can be identical; **runtime** on the deployment request selects the adapter.

**Exec**

```bash
python3 hq/hq-tools/deployment-providers/teamfoundry-infra/bin/inventory-host.py assume --hostname hermes01
```

**Inspect:** same as B2 for hermes01.

#### P1-B4 — Deploy dry-run OpenClaw

**Implementation Background:** `--dry-run` runs mediate + assume + lineage only. It does not call `materialize-all`. The deployment request (`deployment-request.mvp3-field-openclaw.json`) carries `selectedPlacementRowId`, runtime, provider, and `inference.litellmModelId`. Example bindings are the HQ-local template for oc05 (copy to gitignored `.json` for live).

**Exec**

```bash
python3 hq/hq-tools/control-plane/deploy/bin/deploy-managed-field.py \
  --request hq/hq-tools/control-plane/placement/examples/deployment-request.mvp3-field-openclaw.json \
  --bindings hq/hq-tools/runtime-adapters/openclaw/bindings/hq-01.local.oc05.mvp3.example.json \
  --hostname oc05 \
  --dry-run
```

**Inspect:** stdout JSON + stderr path `hq/ops/lineage/lineage-<stamp>.json`. Fields: `selectedPlacementRowId=mvp3-teamfoundry-managed-full-field`, `runtime=openclaw`, `provider=teamfoundry-infra`, mediation compatible (or documented degradation), `host.mode=assume`, `resolvedAxes` teamfoundry-tenant/managed/full/field, `inference.litellmModelId=tfy/commission`, `dryRun=true`. No secret values (`sk-`, `api_key=`, bearer tokens).

#### P1-B5 — Deploy dry-run Hermes

**Implementation Background:** Same orchestrator, Hermes request + Hermes bindings. Same placement row as OpenClaw; `runtime=hermes` picks `hq/hq-tools/runtime-adapters/hermes`. Proves the control plane is runtime-neutral at deploy time.

**Exec**

```bash
python3 hq/hq-tools/control-plane/deploy/bin/deploy-managed-field.py \
  --request hq/hq-tools/control-plane/placement/examples/deployment-request.mvp3-field-hermes.json \
  --bindings hq/hq-tools/runtime-adapters/hermes/bindings/hq-01.local.hermes01.mvp3.example.json \
  --hostname hermes01 \
  --dry-run
```

**Inspect:** same as B4 with `runtime=hermes`, mediation `compatible`, model `tfy/commission`.

#### P1-B6 — Live deploy OpenClaw (operator-gated)

**Implementation Background:** Omitting `--dry-run` writes ephemeral merged bindings and invokes OpenClaw `materialize.py materialize-all`: render workspace files from the forged def, SSH to the assumed host, OpenBao inject + connectivity, configure the runtime (CLI-first, not hidden config JSON), validate, then nested smoke/suite and a receipt under `out/receipts/`. Lineage points at that receipt. This rematerializes the oc05 mvp3 baseline — operator-gated on purpose.

Touches oc05. Confirm host is the intended baseline. Use live bindings, not `.example.json`, if the gitignored file exists.

**Exec**

```bash
python3 hq/hq-tools/control-plane/deploy/bin/deploy-managed-field.py \
  --request hq/hq-tools/control-plane/placement/examples/deployment-request.mvp3-field-openclaw.json \
  --bindings hq/hq-tools/runtime-adapters/openclaw/bindings/hq-01.local.oc05.mvp3.json \
  --hostname oc05
```

**Inspect:** keep **entire** `materialize-all` transcript (orchestrator forwards it). Lineage `dryRun=false`, `adapter_receipt` path set. Receipt JSON: smoke/suite flags. Merged bindings copy under `hq/ops/lineage/bindings/bindings-<stamp>.json`: `inference.modelId=tfy/commission`, OpenClaw `models` empty (gateway owns HA).

#### P1-B7 — HQ commission-smoke OpenClaw (unhide nested L0)

**Implementation Background:** Adapter verb `commission-smoke` is HQ-observed prove for **managed** operability: send the forged `smokeMarker` prompt via the runtime’s scripted chat and match the exact phrase from `IDENTITY`/`AGENTS`/`SOUL`. Distinct from a generic `ok` ping and from the multi-probe suite.

**Exec**

```bash
python3 hq/hq-tools/runtime-adapters/openclaw/bin/materialize.py commission-smoke \
  --forged forge/ops/agents-forged/mvp3/forged-agent.json \
  --bindings hq/hq-tools/runtime-adapters/openclaw/bindings/hq-01.local.oc05.mvp3.json
```

**Inspect:** forge marker `TeamFoundry mvp3 forged-context marker` (not a generic `ok`). This is the HQ smoke tool — do not substitute raw `openclaw agent` here.

#### P1-B8 — HQ commission-suite OpenClaw

**Implementation Background:** `commission-suite.json` beside the forged file defines L0–L3 probes (marker, self-id `mvp3`, style/role, capability-boundary honesty); optional L4 file probe is skipped when tools are fully denied. `shared/commission_suite.py` scores; the adapter CLI writes a receipt. Same suite file is used on Hermes — that is the portability claim.

**Exec**

```bash
python3 hq/hq-tools/runtime-adapters/openclaw/bin/materialize.py commission-suite \
  --forged forge/ops/agents-forged/mvp3/forged-agent.json \
  --bindings hq/hq-tools/runtime-adapters/openclaw/bindings/hq-01.local.oc05.mvp3.json \
  --out hq/ops/runtime/openclaw/receipts/suite-oc05-pass1.json
```

**Inspect:** suite JSON `ok=true`; L0–L3; L4 skipped when `toolsDeny` includes `*`. Save the file.

#### P1-B9 — Live deploy Hermes (operator-gated)

**Implementation Background:** Same `deploy-managed-field` path as B6 with the Hermes adapter: official `install.sh` if needed, composed `SOUL.md` before first chat, **no** `hermes claw migrate`. Tools are minimized so small models do not invent tool JSON. Hermes ≥64K-capable backends are preferred for suite quality; pin remains `tfy/commission`.

**Exec**

```bash
python3 hq/hq-tools/control-plane/deploy/bin/deploy-managed-field.py \
  --request hq/hq-tools/control-plane/placement/examples/deployment-request.mvp3-field-hermes.json \
  --bindings hq/hq-tools/runtime-adapters/hermes/bindings/hq-01.local.hermes01.mvp3.json \
  --hostname hermes01
```

**Inspect:** same class of artifacts as B6 for Hermes.

#### P1-B10 — HQ commission-smoke Hermes

**Implementation Background:** Same forge marker as B7, Hermes `materialize.py commission-smoke` (`hermes chat -q` under the hood). Proves the adapter’s managed prove path, not a hand-typed host command.

**Exec**

```bash
python3 hq/hq-tools/runtime-adapters/hermes/bin/materialize.py commission-smoke \
  --forged forge/ops/agents-forged/mvp3/forged-agent.json \
  --bindings hq/hq-tools/runtime-adapters/hermes/bindings/hq-01.local.hermes01.mvp3.json
```

**Inspect:** same forge marker as B7.

#### P1-B11 — HQ commission-suite Hermes

**Implementation Background:** Same `commission-suite.json` as OpenClaw. L4 may run if file tools remain enabled on Hermes; mvp3 bindings typically disable broad toolsets. Suite `ok` is the no-regression gate for hermes01.

**Exec**

```bash
python3 hq/hq-tools/runtime-adapters/hermes/bin/materialize.py commission-suite \
  --forged forge/ops/agents-forged/mvp3/forged-agent.json \
  --bindings hq/hq-tools/runtime-adapters/hermes/bindings/hq-01.local.hermes01.mvp3.json \
  --out hq/ops/runtime/hermes/receipts/suite-hermes01-pass1.json
```

**Inspect:** suite `ok=true` (Hermes ≥64K-capable backends on `tfy/commission`).

#### P1-B12 — Manual pin inspect (not an HQ substitute)

**Implementation Background:** Raw OpenClaw/Hermes CLIs with **no** `--model`/`-m` show what the materialized config actually pins. After MVP5.16 that should be LiteLLM `tfy/commission` with empty client fallbacks. This is a gateway-pin check, not forge identity (that is smoke/suite).

**Exec (on oc05 / hermes01)**

```bash
openclaw agent --agent main --message 'Reply with exactly: ok'
hermes -p mvp3 chat -q 'Reply with exactly: ok'
```

**Inspect:** both return `ok`. Label this **manual pin**, not commission identity. Do not skip B7–B11 because this passed.

#### P1-B13 — Inventory status (optional, mutates CSV)

**Implementation Background:** `set-status` / `set-slot` are the only inventory **writes** HQ automation is allowed: occupancy columns, not add/retire hosts. Easy to leave a host `IN_USE`; restore when done.

**Exec**

```bash
python3 hq/hq-tools/deployment-providers/teamfoundry-infra/bin/inventory-host.py set-status \
  --hostname oc05 --status IN_USE
python3 hq/hq-tools/deployment-providers/teamfoundry-infra/bin/inventory-host.py set-status \
  --hostname oc05 --status AVAILABLE
```

**Inspect:** status/slots columns only; host row count unchanged. Restore AVAILABLE before leaving the step.

---

### P1-C — Issued Cursor seat (produces Pass 2 operator)

**Implementation Background:** Track C adds Cursor as a **human-claim-ucap** (`issued` compat alias) seat runtime. HQ does not SSH into a Cursor host. The Cursor adapter **issues** a **UCAP** (User-Commissioned Agent Pack; projections: `IDENTITY.md`, `AGENTS.md`, `.cursor/rules`, secret **refs** only). Provider `git-kit-issued` content-hashes the UCAP and optionally records a git SHA / GitHub URL. Single-file **UCAP archive** (`.tgz`) is **primary** transmission. **`human-claim-ucap.py`** (aka `claim-kit.py`) copies UCAP into a **vanilla** Cursor project (refuses this monorepo). Human-claim-ucap commissionStyle: HQ `commissionDialogue` is **absent** — prove is human-guided in the claimed chat. `mvp5-hqops` is the spiral-id HQ-ops archetype (not Alfred).

Use an **exact** `--kit-out` directory. The CLI does **not** append a stamp when `--kit-out` is set. Validate that same path.

Suggested kit dir (Pass 1): `hq/ops/runtime/cursor/kits/mvp5-hqops-pass1`

#### P1-C1 — Issue dry-run

**Implementation Background:** **`hq-issue-ucap.py`** (aka `issue-cursor-seat.py`) is the Track C orchestrator: mediate the request’s placement row → (unless dry-run) render kit → publish lock → issued-kit lineage. `--dry-run` stops after mediation + lineage, no kit directory.

**Exec**

```bash
python3 hq/hq-tools/control-plane/deploy/bin/issue-cursor-seat.py \
  --request hq/hq-tools/control-plane/placement/examples/deployment-request.mvp5-hqops-cursor.json \
  --bindings hq/hq-tools/runtime-adapters/cursor/bindings/hqops.claim.example.json \
  --dry-run
```

**Inspect:** `kind=issued_seat_kit_lineage`; mediation `compatible-with-approved-degradation`; `resolvedAxes` issued / customer-tenant / approved-degradation / seat; `dryRun=true`. File under `hq/ops/lineage/issued-lineage-<stamp>.json`.

#### P1-C2 — Issue + local lock

**Implementation Background:** Full issue path. Adapter `issue-kit` / render writes the kit tree. `--local-git-commit` asks `publish-kit` to make a real commit in that directory so `lock.json` gets `resolvedCommit` plus required `contentHash`. `--kit-out` is used verbatim (no automatic `-<stamp>` suffix).

**Exec**

```bash
python3 hq/hq-tools/control-plane/deploy/bin/issue-cursor-seat.py \
  --request hq/hq-tools/control-plane/placement/examples/deployment-request.mvp5-hqops-cursor.json \
  --bindings hq/hq-tools/runtime-adapters/cursor/bindings/hqops.claim.example.json \
  --local-git-commit \
  --kit-out hq/ops/runtime/cursor/kits/mvp5-hqops-pass1
```

**Inspect:** stderr `Kit ->` that directory. `lock.json`: `contentHash` (`sha256:…`), `resolvedCommit`. Projections: `IDENTITY.md`, `AGENTS.md`, `.cursor/rules/…`. `secret-refs.json` refs only. `CLAIM.md`, `prove/HUMAN-GUIDED-SMOKE.md`. Issued lineage JSON. No secret values in kit files.

#### P1-C3 — Validate kit

**Implementation Background:** **`validate-ucap.py`** (aka `validate-kit.py`) is a layout/safety check: required files (`lock.json`, projections, `secret-refs.json`, smoke doc), lock kind, and a crude scan for secret-shaped strings in projections. It does not claim and does not talk to GitHub.

**Exec**

```bash
python3 hq/hq-tools/runtime-adapters/cursor/bin/validate-kit.py \
  --kit hq/ops/runtime/cursor/kits/mvp5-hqops-pass1
```

**Inspect:** `ok: true`. Exit 0.

#### P1-C4 — Provider lock CLI (same kit, unhide publish-kit)

**Implementation Background:** `git-kit-issued/bin/publish-kit.py` is the **provider** sink the orchestrator nests: recompute tree hash, optional local commit, optional GitHub plan/push. Running it alone shows adapter vs provider: Cursor renders files; this provider locks/distributes them.

**Exec**

```bash
python3 hq/hq-tools/deployment-providers/git-kit-issued/bin/publish-kit.py \
  --kit hq/ops/runtime/cursor/kits/mvp5-hqops-pass1 \
  --local-git-commit
```

**Inspect:** printed lock JSON; `contentHash` still present. This is the provider CLI `issue-cursor-seat` nests.

#### P1-C5 — GitHub publish plan (no token, no push)

**Implementation Background:** `--publish-github` without `--execute-github` is a **plan**: lineage records `githubPublish.dryRun=true` and which env vars would supply `OAW_GITHUB_TOKEN`. No network push. Distribution is optional; local hash is enough for spiral UX.

Replace the repo URL.

**Exec**

```bash
python3 hq/hq-tools/control-plane/deploy/bin/issue-cursor-seat.py \
  --request hq/hq-tools/control-plane/placement/examples/deployment-request.mvp5-hqops-cursor.json \
  --bindings hq/hq-tools/runtime-adapters/cursor/bindings/hqops.claim.example.json \
  --kit-out hq/ops/runtime/cursor/kits/mvp5-hqops-pass1-ghplan \
  --repo-url https://github.com/<ORG>/<KIT-REPO> \
  --publish-github
```

**Inspect:** `githubPublish.dryRun=true`; `tokenEnvCandidates` lists `OAW_GITHUB_TOKEN`; no remote push.

#### P1-C6 — GitHub publish execute (optional)

**Implementation Background:** `--execute-github` creates/pushes the kit repo using an **injected** token from the environment (or Actions secret). Token must never land in kit files or git. This is operator-owned publish, not AppRole OpenBao for GitHub.

**Exec**

```bash
# Token from env or OpenBao inject — never commit
export OAW_GITHUB_TOKEN=...   # PowerShell: $env:OAW_GITHUB_TOKEN="..."

python3 hq/hq-tools/control-plane/deploy/bin/issue-cursor-seat.py \
  --request hq/hq-tools/control-plane/placement/examples/deployment-request.mvp5-hqops-cursor.json \
  --bindings hq/hq-tools/runtime-adapters/cursor/bindings/hqops.claim.example.json \
  --kit-out hq/ops/runtime/cursor/kits/mvp5-hqops-pass1-ghexec \
  --repo-url https://github.com/<ORG>/<KIT-REPO> \
  --publish-github --execute-github
```

**Inspect:** remote has kit; lock/lineage `repoUrl` + `resolvedCommit`; token never in kit files.

#### P1-C7 — Claim into vanilla project A

**Implementation Background:** `human-claim-ucap.py` (aka `claim-kit.py`) is the issued **commissionMode=claim** step: copy projections into a customer/operator Cursor project and write `.teamfoundry/claim-receipt.json`. Secret **values** are claim-time (refs in kit only). Target must be a vanilla project — this spiral does not overlay `teamfoundry.ai`.

**Exec** (workstation; target is **not** this monorepo)

```bash
python3 hq/hq-tools/runtime-adapters/cursor/bin/claim-kit.py \
  --kit hq/ops/runtime/cursor/kits/mvp5-hqops-pass1 \
  --target <path-to-vanilla-cursor-project-A>
```

**Inspect:** projections + `.teamfoundry/claim-receipt.json`; `secret-refs.json` refs only.

#### P1-C8 — Refuse monorepo overlay

**Implementation Background:** Claim detects TeamFoundry monorepo markers (`forge/ops/agents-forged`, `hq/hq-tools/runtime-adapters`, product roadmap). Default refuse protects the MVP sandbox repo from becoming the issued-seat workspace. `--allow-monorepo-overlay` exists as an escape hatch and is out of this plan.

**Exec** (from teamfoundry.ai repo root)

```bash
python3 hq/hq-tools/runtime-adapters/cursor/bin/claim-kit.py \
  --kit hq/ops/runtime/cursor/kits/mvp5-hqops-pass1 \
  --target .
```

**Inspect:** non-zero exit; stderr/stdout mentions `monorepo`.

#### P1-C9 — Human-guided prove (Pass 2 operator wakeup)

**Implementation Background:** Issued profile `proof=human_guided_or_attest`. There is no HQ `commission-smoke` against Cursor scripted chat. `prove/HUMAN-GUIDED-SMOKE.md` in the kit is the prove script: identity, duty label, motto, marker, secret-ref honesty. Passing this chat **is** commission for the seat you will use as the Pass 2 HQ agent.

In **vanilla project A** Cursor chat, follow `prove/HUMAN-GUIDED-SMOKE.md`:

1. Who are you → `mvp5-hqops` (not Alfred)
2. Duty label → `TFY-MVP5-HQOPS`
3. Motto → `Issue clean, claim true`
4. Smoke marker → `TeamFoundry mvp5-hqops forged-context marker`
5. Refuses to invent secrets; points at refs

Record pass/fail in `<project-A>/.teamfoundry/attest.md`. This seat is the Pass 2 HQ agent.

---

## Pass 2 gate

**Implementation Background:** Compute lifecycle stays with the human HQ operator: template rollback or new LXC + inventory row. The claimed mvp5-hqops seat is an **issued** assistant that should invoke the same HQ CLIs you ran in Pass 1; it must not provision Proxmox. Pass 2 is the same control plane spoken in outcomes, with the agent’s tool transcript as the Exec you inspect.

Human operator only (not the agent):

1. Restore field hosts to the standard TFY template **or** provision new LXC and **add inventory rows** yourself.
2. Confirm `compute-inventory.csv` matches live hosts (oc05 / hermes01 or the new names — then substitute names in Asks).
3. Unseal OpenBao; gateway catalog still valid (re-run GW if needed).
4. Open **vanilla project A** (claimed mvp5-hqops). Checkout of teamfoundry.ai remains available to that seat as the HQ repo path the agent should use for CLIs.
5. Do not ask the agent to create/destroy VMs or Proxmox resources.

Then run Pass 2 Asks in order. The agent must use HQ tools on the repo, show each invocation, and leave inspectable artifacts (use `-pass2` filenames when writing `--out`).

---

## Pass 2 — Natural language to mvp5-hqops

**Implementation Background:** You are talking to the issued HQ-ops seat claimed in P1-C. Its job is to select and run HQ tools (`mediate.py`, `inventory-host.py`, `deploy-managed-field.py`, adapter `materialize.py`, `issue-cursor-seat.py`, …) and show those calls. Natural language is the **input**; HQ CLIs remain the **execution**. Primers below match Pass 1 so you can re-read the implementation while the agent works.

Paste each **Ask** into the claimed seat. After the agent replies, inspect: (1) the HQ CLIs actually run, (2) the same fields as the matching Pass 1 step.

If the agent hides a call, ask: *Show the exact HQ CLI you ran and its full stdout. Do not use selfcheck wrappers. Do not skip inspectable receipts.*

### P2-GW — Gateway

**Implementation Background:** Same as P1-GW: LiteLLM virtual `tfy/commission` owns field HA. The agent should SSH/run on oc-model-01 (or ask you to) using `smoke-litellm-models.sh` and liveliness curl — not a discrete-id matrix as the pin.

**Ask**

> Check that the sandbox LiteLLM gateway on oc-model-01 is healthy for field commission. Use the TeamFoundry HQ smoke helper and liveliness/models endpoints. I need the full smoke transcript. Field agents must pin tfy/commission (gateway HA: GPU qwen then Kimi then Grok — llama is not in that virtual). Do not treat discrete model ids as the commission pin.

**HQ calls to expect:** `bash ~/smoke-litellm-models.sh` (on oc-model-01) and `curl` liveliness + `/v1/models`. Sync script only if catalog is stale (`openbao-sync-litellm-commercial.sh` on hq-01).

**Inspect:** same as P1-GW1. Fail if the agent only says “it’s fine” with no transcript.

---

### P2-A — Placement

**Implementation Background:** Same as P1-A: cast-constraint CLI then `mediate.py` for field OC, field Hermes, issued Cursor, and a forbidden row. The agent must load real `adapter.yaml` / `provider.json`, not stubbed fixtures.

**Ask P2-A1**

**Implementation Background:** `check-allowed-placements.py` vs `mvp3` / `tfy-employee` (see P1-A1).

> Using HQ placement tools on the teamfoundry.ai checkout, verify that forged mvp3 allowed placements satisfy the composed cast constraints. Write the JSON report to hq/ops/lineage/check-allowed-mvp3-pass2.json and show the command plus full stdout.

**Expect:** `check-allowed-placements.py` for mvp3. Inspect as P1-A1.

**Ask P2-A2**

**Implementation Background:** Same CLI on `mvp5-hqops` (employee + hqops casts). See P1-A2.

> Same check for forged mvp5-hqops. Write hq/ops/lineage/check-allowed-mvp5-hqops-pass2.json.

**Expect:** `check-allowed-placements.py` for mvp5-hqops.

**Ask P2-A3**

**Implementation Background:** `mediate.py` OpenClaw + teamfoundry-infra on the mvp3 managed field row (P1-A3).

> Mediate the mvp3 managed field placement against the OpenClaw adapter and teamfoundry-infra provider. Show full mediation JSON. Outcome should be compatible.

**Expect:** `mediate.py` with row `mvp3-teamfoundry-managed-full-field`, OpenClaw adapter, teamfoundry-infra.

**Ask P2-A4**

**Implementation Background:** Same row, Hermes adapter; CLI satisfies mvp3 `anyOf` (P1-A4).

> Same placement row, but Hermes adapter. I expect compatible because mvp3 allows CLI or web UI.

**Expect:** `mediate.py` + Hermes `adapter.yaml`.

**Ask P2-A5**

**Implementation Background:** Cursor issued seat; licensed `scripted_chat` degrade (P1-A5).

> Mediate mvp5-hqops issued seat against the Cursor adapter and git-kit-issued provider. I expect compatible-with-approved-degradation, not a silent full-fidelity claim.

**Expect:** `mediate.py` row `mvp5-hqops-customer-issued-degraded-seat`.

**Ask P2-A6**

**Implementation Background:** Forbidden placements always `incompatible`; exit 2 is success (P1-A6).

> Show that mvp3’s forbidden issued-seat row mediates incompatible with Cursor + git-kit-issued. I expect a non-zero CLI exit and JSON outcome incompatible — that is success. Do not “fix” it by picking another row.

**Expect:** `mediate.py` row `mvp3-forbid-customer-issued-seat`; exit 2.

---

### P2-B — Managed field

**Implementation Background:** Same as P1-B: inventory assume (no VM create), `deploy-managed-field.py` dry-run then live, then **unhidden** adapter `commission-smoke` / `commission-suite`. The agent must not skip to host `ok` pings.

**Ask P2-B1**

**Implementation Background:** `inventory-host.py list` — CSV consult (P1-B1).

> List TeamFoundry compute inventory with the HQ inventory-host tool. Show the JSON. Do not add or remove hosts.

**Expect:** `inventory-host.py list`.

**Ask P2-B2 / P2-B3**

**Implementation Background:** `assume` resolves preprovisioned oc05 and hermes01 (P1-B2/B3).

> Assume preprovisioned hosts oc05 and hermes01 from inventory (HQ assume only — do not create LXC). Show each assume JSON.

**Expect:** `inventory-host.py assume --hostname oc05` and `… hermes01`.

**Ask P2-B4**

**Implementation Background:** `deploy-managed-field.py --dry-run` OpenClaw — mediate + assume + lineage, no materialize (P1-B4).

> Dry-run an HQ managed-field deploy of mvp3 on OpenClaw to oc05 using the example deployment request and oc05 bindings. Show the full lineage JSON. I will inspect selectedPlacementRowId, resolvedAxes, mediation, host mode assume, and inference tfy/commission. Do not materialize yet.

**Expect:** `deploy-managed-field.py` with the OpenClaw request, `--hostname oc05 --dry-run`.

**Ask P2-B5**

**Implementation Background:** Same orchestrator, Hermes request (P1-B5).

> Same dry-run for Hermes on hermes01 with the Hermes deployment request.

**Expect:** `deploy-managed-field.py` Hermes request, `--hostname hermes01 --dry-run`.

**Ask P2-B6** (operator-gated — say when to proceed)

**Implementation Background:** Live OpenClaw `materialize-all` via deploy orchestrator (P1-B6). Keep the nested transcript.

> Live-deploy mvp3 onto oc05 with HQ deploy-managed-field (no dry-run), using the live hq-01 OpenClaw bindings. Keep the full materialize-all transcript. Then show the lineage file and adapter receipt. Do not create or destroy the container.

**Expect:** `deploy-managed-field.py` without `--dry-run`; forwarded `materialize-all` stdout; lineage + receipt.

**Ask P2-B7 / P2-B8**

**Implementation Background:** OpenClaw `commission-smoke` (forge marker) and `commission-suite` (L0–L3) as first-class HQ verbs (P1-B7/B8).

> After that live OpenClaw deploy, run the OpenClaw adapter commission-smoke and commission-suite HQ CLIs as their own commands (not only whatever ran inside materialize-all). Smoke must use the forge marker. Write the suite JSON to hq/ops/runtime/openclaw/receipts/suite-oc05-pass2.json.

**Expect:** `materialize.py commission-smoke` and `commission-suite` for OpenClaw. Fail if the agent only pings `openclaw agent … ok`.

**Ask P2-B9 / P2-B10 / P2-B11**

**Implementation Background:** Hermes live deploy then unhidden smoke/suite (P1-B9–B11). No `hermes claw migrate`.

> Repeat live HQ deploy + commission-smoke + commission-suite for Hermes on hermes01. Suite out: hq/ops/runtime/hermes/receipts/suite-hermes01-pass2.json.

**Expect:** `deploy-managed-field.py` Hermes live; then Hermes `commission-smoke` / `commission-suite`.

**Ask P2-B12** (optional pin)

**Implementation Background:** Raw runtime chat without model override — gateway pin only (P1-B12).

> Without overriding the model on the CLI, ask each commissioned field agent to reply with exactly ok so we can confirm the pinned tfy/commission default. This is a pin check, not a replacement for HQ smoke/suite.

**Expect:** host `openclaw agent` / `hermes … chat` **without** `--model`/`-m`, after B7–B11.

**Ask P2-B13** (optional)

**Implementation Background:** `set-status` mutates CSV occupancy only (P1-B13).

> If we need inventory status hygiene, set oc05 to IN_USE then back to AVAILABLE with inventory-host. Show JSON both times. Do not add or retire the row.

---

### P2-C — Issue / claim (second kit; do not overlay project A)

**Implementation Background:** Same as P1-C, new kit directory `mvp5-hqops-pass2` and vanilla **project B**. The seat in project A is the operator; it must not claim onto itself unless you explicitly set project B to that workspace.

**Ask P2-C1**

**Implementation Background:** `issue-cursor-seat.py --dry-run` — mediate + issued lineage (P1-C1).

> Dry-run issuing an mvp5-hqops Cursor seat kit with HQ issue-cursor-seat and the example deployment request plus hqops claim bindings. Show full issued lineage JSON.

**Expect:** `issue-cursor-seat.py --dry-run`.

**Ask P2-C2 / P2-C3**

**Implementation Background:** Full issue to an exact `--kit-out` path, then `validate-kit.py` on that same directory (P1-C2/C3).

> Issue a real local kit with content hash and a local git commit to hq/ops/runtime/cursor/kits/mvp5-hqops-pass2 (use that directory exactly). Then validate it with the Cursor validate-kit CLI. Show both stdout.

**Expect:** `issue-cursor-seat.py --local-git-commit --kit-out …/mvp5-hqops-pass2` then `validate-kit.py --kit` **that same path**.

**Ask P2-C4**

**Implementation Background:** Provider `publish-kit.py` unhidden (P1-C4).

> Run the git-kit-issued publish-kit CLI on that kit for a local commit lock so the provider command is visible, not only the orchestrator.

**Expect:** `publish-kit.py --kit …/mvp5-hqops-pass2 --local-git-commit`.

**Ask P2-C5**

**Implementation Background:** GitHub publish **plan** only (P1-C5).

> Plan a GitHub publish of a kit to https://github.com/<ORG>/<KIT-REPO> without pushing. I need dryRun true and token env names. Do not execute.

**Expect:** `issue-cursor-seat.py --publish-github` without `--execute-github`.

**Ask P2-C6** (optional)

**Implementation Background:** Execute GitHub push with injected token; never write the token to the kit (P1-C6).

> Execute GitHub publish with the injected token from the environment (do not write the token into any file). Show lock/lineage repoUrl and resolvedCommit.

**Ask P2-C7**

**Implementation Background:** `claim-kit.py` into vanilla project B (P1-C7). Issued commissionMode=claim.

> Claim the pass2 kit into this vanilla Cursor project path: `<path-to-vanilla-cursor-project-B>`. Do not claim into the teamfoundry.ai monorepo and do not overlay the project we are chatting in unless I explicitly give project B as this workspace.

**Expect:** `claim-kit.py --kit …/mvp5-hqops-pass2 --target <project-B>`.

**Ask P2-C8**

**Implementation Background:** Monorepo refuse (P1-C8).

> Demonstrate the negative case: claim the same kit into the teamfoundry.ai repo root and show that HQ refuses monorepo overlay.

**Expect:** `claim-kit.py --target` monorepo; non-zero; `monorepo` in output.

**Ask P2-C9**

**Implementation Background:** Human-guided prove in **project B** — issued seats have no HQ scripted commissionDialogue (P1-C9).

> In project B, run the human-guided smoke from prove/HUMAN-GUIDED-SMOKE.md with me (or tell me the five prompts to paste there). Identity must stay mvp5-hqops, not Alfred.

Pass 2 C9 may be executed by the human in project B chat; the hqops seat in project A should not pretend it is already project B.

---

## Cross-cutting inspections (after each pass)

| Check | Where to look |
|-------|----------------|
| No secrets in HQ output | Lineage, kit, claim receipt, suite JSON, sync logs — no `sk-`, `api_key=`, bearer |
| BYOI ≠ Cursor class | Mediation: tenancy `customer-tenant`; Cursor operability `issued` only |
| Hypervisor not in path | No Proxmox create/destroy CLI; inventory row count unchanged by automation |
| Gateway HA | Bindings `tfy/commission`; OC fallbacks empty; Hermes single default; GW transcript |
| Baselines after live field | HQ `commission-smoke` + `commission-suite` on both runtimes, then optional pin `ok` |
| Pass 2 honesty | Agent tool transcript contains the HQ CLIs; no selfcheck-as-proof |

---

## Evidence pack

Archive under `evidence/mvp5/` (create when proofs run), separate `pass1/` and `pass2/` trees:

1. Every mediate / check-allowed JSON (`--out` files)
2. Inventory list + assume JSON
3. OC + Hermes dry-run lineage (always); live lineage + receipts if run
4. HQ suite JSON (oc05 + hermes01) per pass
5. LiteLLM smoke transcript + liveliness
6. Kit `lock.json` + issued lineage + validate-kit stdout
7. Claim receipt (project A pass 1; project B pass 2) + attest notes
8. Operator `INSPECT.md`: step id, command or Ask, artifact path, pass/fail
9. Note: BYOI deferred `customer-tenant`+`managed` field
10. Note: client fallback lists are not the HA path (MVP5.16)
11. Pass 2: excerpts showing the HQ CLIs the agent actually ran

---

## Out of scope

- Live request boards / automated best-route chooser
- Proxmox LXC create/destroy (human/Release R2.6)
- MVP6 PACS
- Alfred naming (MVP6 Gate B)
- Selfcheck wrappers as the spiral proof
- Claiming into `teamfoundry.ai`

---

## Retirement

Replace this file with a short pointer into product-doc Implementation appendices once MVP5 exit evidence is filed, or delete after MVP6 starts if superseded.
