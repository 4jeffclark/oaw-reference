> **Pending vocabulary review.** Ported from a historical branch for context
> only. Identifiers in this document are **not** product law. Do not apply
> UCAP, ingots, or Catalog → Bench → Operations as current names.

# MVP5 Deployment Vocabulary Refactor & Certify Plan

**Document:** Refactor implementation + certify brief for cloud agents and test operators  
**Branch:** `mvp5-vocabandcertify` (do **not** merge to `main` until certify green)  
**Normative refs:** [`TeamFoundry-Product-Documentation.md`](./TeamFoundry-Product-Documentation.md) (product law post-refactor), [`TeamFoundry-Product-Roadmap.md`](./TeamFoundry-Product-Roadmap.md) § MVP5 (sequencing), [`MVP5-Temporary-Test-Plan.md`](./MVP5-Temporary-Test-Plan.md) (two-pass certify)

**Status:** Implementation plan  
**Purpose:** Harden MVP5 deployment vocabulary so deployment code makes sense at MVP5 exit. Framework clarification is in-band for MVP5 true exit; implementation vocabulary was under-specified while shipping use cases. Sole dev tolerates rename regressions if the result is coherent.

**Prior rename (complete; out of band for this plan):** Foundry product noun **`inventories` → `ingots`** (pre-cast semantic stock; tree `foundry/ops/ingots/`). **Compute inventory** and adapter “pathway inventory” jargon are unchanged.

---

## Pre-execution Review Checklist

**For Jeff** — work through before executing packages 5.18+.

- [ ] Product doc skim: [Overview](./TeamFoundry-Product-Documentation.md#overview) intact; [Platform → Placement](./TeamFoundry-Product-Documentation.md#placement) + [Implementation → Foundry/Forge/HQ](./TeamFoundry-Product-Documentation.md#implementation-overview) feel right (not heavy-handed); Document structure: Overview → Platform → Implementation → Appendices (Glossary = Appendix A).
- [ ] [Glossary](./TeamFoundry-Product-Documentation.md#appendix-a--glossary) complete as **product vocabulary** (Foundry, Forge, HQ, ingot, cast, forged, UCAP, commissionStyle, L0–L4, boundary operators, interface bundles/atoms, placement axes, prove posture, etc.); not a code index.
- [ ] Locked nouns confirmed: `commissionStyle` trio (`hq-push-forged`, `human-claim-ucap`, `hq-a2a-forged`), UCAP + archive primary delivery, CLI who-verb-object names, schema/field tokens in [5.18](#package-518--vocabulary--schema), mandatory renames in [5.21](#package-521--script-nomenclature--provider-sinks--folder-renames) (`hq-push-forged.py`, `hq-issue-ucap.py`, `human-claim-ucap.py`, `validate-ucap.py`, `publish-ucap.py`, `hq-mediate-placement.py`, `git-ucap-publish`, `deploy-config`, `render-workspace`, sink `commit_locked_ucap`, `issued-ucap-lineage`, `commissionStyleSupported`).
- [ ] Cutover rule: aliases/symlinks OK through certify ([5.22](#package-522--certify-against-test-plan)); after green per merge exit [5.23](#package-523--merge-to-main-exit-gate), retire old names.
- [ ] Sequencing choice: default A ([5.18](#package-518--vocabulary--schema) → [5.19](#package-519--adapter-declarations--grokbot-stub) → [5.20](#package-520--mediation-bundle-checks) → [5.21](#package-521--script-nomenclature--provider-sinks--folder-renames) → [5.22](#package-522--certify-against-test-plan)) unless noted.
- [ ] Certify ownership: Pass 1 = Jeff + Grok Bot (Dev) pairing per test plan; Pass 2 = Jeff in Cursor IDE + TFY infra with claimed mvp5-hqops; cloud agents do impl only.
- [ ] Branch rule: work on `mvp5-vocabandcertify`; no merge to `main` until [5.22](#package-522--certify-against-test-plan)/[5.23](#package-523--merge-to-main-exit-gate) green.
- [ ] **Go / hold:** __________ (Jeff marks **Go** when execution may start)

---

**Vocabulary delta since Package 5.17** (locked in post-5.17 planning):

- **`commissionStyle`** (primary field name) replaces overloaded `hqOperability` as the commission-workflow noun; `hqOperability` retained as compatibility alias during certify.
- **New commissionStyle tokens:** `hq-push-forged` (HQ pushes forged projection onto host), `human-claim-ucap` (human/user agent claims UCAP), `hq-a2a-forged` (HQ delivers over agent-to-agent path). Replaces `managed`, `issued`, `reach-brokered` with who-verb-object naming.
- **UCAP** (User-Commissioned Agent Pack) = customer-facing **payload** name for user-commissioned handoff (replaces "commission kit" / "kit tree"). **Transmission:** single-file **UCAP archive** (`.tgz`) is **primary** delivery; git fetch is advanced optional. **TFY publish tracking** (`git-kit-issued` contentHash + lineage) is internal TFY business, not customer-facing vocabulary.
- **Boundary/zoom model:** Keep L0–L4, boundary operator, interface bundles/atoms. Inside-agent "become" is **not** a placement operator. Provider id `git-kit-issued` may remain as implementation name with note that it publishes/tracks UCAPs (or plan rename as later package).
- **Customer-facing language:** where docs said "kit" / "commission kit," add UCAP terminology. Adapter `materializeFiles` sink produces a UCAP; archive wrap is primary delivery. Contrast **user-commissioned** (UCAP) vs **HQ-commissioned** (`hq-push-forged` / `hq-a2a-forged`).

---

## 1. Purpose, Non-Goals, Success Criteria

### Why Now

- Implementation vocabulary is under-specified: after time away, names no longer precisely name intention.
- MVP5 is marked COMPLETE in places but is **untested** end-to-end in certified infra.
- Sole dev is tolerant of rename regressions if **deployment code makes sense at MVP5 exit**.
- Framework hardening (vocabulary + certify) is in-band for MVP5 exit before advancing to MVP6 PACS.
- **Product documentation had NO glossary** — coding agents need normative definitions to prevent drift.

### What This Refactor Is

1. **Vocabulary precision:** deployment types (L0), boundary operators, interface bundles/atoms, prove posture, and the rule that **`hqOperability` is commission style**—not "which doors exist."
2. **Grok Bot stub:** runtime adapter skeleton + boundary-interface declaration only; **no** full become/claim implementation (MVP6+).
3. **Certify in infra:** two-pass test plan against TFY+Cursor infra (not beach/grok); baselines must pass under new nouns.
4. **Glossary:** Normative definitions for locked MVP5 vocabulary in product doc (UCAP, commissionStyle, CLI names, placement terms). The Glossary is authoritative for coding agents to prevent terminology drift.

### What This Is Not

- **Not** full grokbot become/claim (MVP6+).
- **Not** PACS integration (MVP6).
- **Not** live A2A / Temporal workflows (MVP7/MVP8).
- **Not** Proxmox create/destroy (Release R2.6).
- **Not** a rewrite of all spiral docs—just the product doc + roadmap + this plan.

### Success Criteria

1. **Deployment code makes sense:** boundary operator, interface bundles/atoms, prove posture, L0 deployment types, and adapter `boundaryInterfaces[]` declarations are coherent and documented.
2. **Tests pass under new nouns:** two-pass [`MVP5-Temporary-Test-Plan.md`](./MVP5-Temporary-Test-Plan.md) green on `mvp5-vocabandcertify` branch against live TFY infra + Cursor issued seats.
3. **Product doc is declarative:** post-refactor MVP5 end-state is the normative product truth (not "we will someday").
4. **Roadmap has self-contained section:** MVP5 vocabulary+certify packages at the end of MVP5, before MVP6.
5. **Glossary exists:** Normative definitions for locked MVP5 vocabulary in [`TeamFoundry-Product-Documentation.md`](./TeamFoundry-Product-Documentation.md) Glossary section. Coding agents reference the Glossary to prevent terminology drift.

---

## 2. Branch Workflow

| Branch | Role |
|--------|------|
| `mvp5-vocabandcertify` | Refactor + certify work; **do not merge to `main` until tests green** |
| `main` | Baseline until certify; merge from `mvp5-vocabandcertify` only after two-pass plan green |

**Commit discipline:** one or few clear commits per deliverable package (docs → vocab/schema → adapter changes → certify evidence). Good messages. Push to `mvp5-vocabandcertify` after each logical unit.

---

## 3. Zoom Model: L0–L4 Structure

### Framing: Interface at Agent Boundary, Operability

Model **interfaces at the agent boundary** and **who operates those boundary interfaces** (human | HQ). Do **not** treat inside-the-agent operations as placement operators. Example: Grok Bot doors = agent-chat + file upload; both **human-operated**; package self-adoption is inside-boundary adapter/forge semantics (L4).

### Levels

| Level | Name | What | Example |
|-------|------|------|---------|
| **L0** | **Deployment type** | Named human story (catalog card) | TFY-hosted HQ-operated host; Customer-hosted HQ-operated host (BYOI); Cursor workspace seat; Grok Bot seat; Pure chat-only seat; Plugin-capable chat seat; HQ-brokered chat seat |
| **L1** | **Composition recipe** | Tenancy + boundary operator + interface bundle + prove posture + runtime+provider | `customer-tenant` + `human` + `agent-chat+file-upload` + `human-guided` + `grokbot`/`git-kit-issued` |
| **L2** | **Interface bundles** | Reusable named door sets | `managed-field-doors` (host-control+SSH+scripted-chat+web-UI), `issued-seat-doors` (FS+IDE+agent-chat), `chat-only-doors`, `plugin-capable-doors`, `reach-brokered-doors` |
| **L3** | **Interface atoms** | Fine-grained doors adapters declare; mediation can check | `host_control`, `ssh_access`, `scripted_chat`, `filesystem_write`, `ide_surface`, `agent_chat`, `file_upload`, `plugin_api`, `brokered_reach` |
| **L4** | **Inside boundary** | Adapter/forge only; NOT placement axes | Agent-led "become" (grokbot package self-adoption is L4 adapter behavior, not L1 composition) |

**Boundary rule:** L0–L3 model the **boundary**. L4 is adapter implementation (how grokbot internally provisions itself after human opens the door via chat+file). Do **not** promote L4 to a placement axis.

---

## 4. L0 Deployment Types (Catalog)

Each L0 type is a **human-facing story** with a canonical L1 recipe underneath. Include in product doc + this plan.

### 4.1 TFY-hosted HQ-operated host

- **Story:** TeamFoundry operates the agent on TeamFoundry infrastructure; HQ pushes forged projection, SSH materializes, HQ observes prove.
- **L1:** `teamfoundry-tenant` + `hq` (boundary operator) + `managed-field-doors` (host-control, SSH, scripted-chat, web-UI) + `hq-observed` (prove) + `hq-push-forged` (commissionStyle) + `openclaw`|`hermes` + `teamfoundry-infra`.
- **Status:** Present (MVP3–5).

### 4.2 Customer-hosted HQ-operated host (BYOI)

- **Story:** Customer provides compute; HQ still operates boundary (SSH, materialize, prove) as in 4.1—but on customer infrastructure.
- **L1:** `customer-tenant` + `hq` + `managed-field-doors` + `hq-observed` + `hq-push-forged` (commissionStyle) + `openclaw`|`hermes` + `customer-infra-provider` (future).
- **Status:** Deferred (noted in product doc as BYOI = tenancy axis; same L1 doors as 4.1, different tenancy).

### 4.3 Cursor Workspace Seat

- **Story:** Developer opens a Cursor project, claims a UCAP (User-Commissioned Agent Pack) archive, and interacts via Cursor IDE surfaces (FS, agent chat, project context).
- **L1:** `customer-tenant` + `human` (boundary operator) + `issued-seat-doors` (FS, IDE, agent-chat) + `human-guided` (prove) + `human-claim-ucap` (commissionStyle) + `cursor` + `git-ucap-publish` (provider; publishes/tracks UCAPs).
- **Status:** Present (MVP5 Track C).

### 4.4 Grok Bot Seat (Stub This Pass)

- **Story:** User chats with agent in a web/mobile surface and optionally uploads files; agent may self-adopt packages (L4 inside-boundary). User or user's agent acts on a UCAP archive.
- **L1:** `customer-tenant` + `human` + `chat-only-doors` (agent-chat, file-upload) + `human-guided` + `human-claim-ucap` (commissionStyle) + `grokbot` + `git-ucap-publish` (provider; publishes/tracks UCAPs).
- **Status:** **Stub only** this refactor—adapter skeleton + `boundaryInterfaces` declaration; no full become/claim (MVP6+).
- **Boundary discipline:** agent-chat + file-upload are **human-operated doors** (L2/L3); package self-adoption is **L4 inside-boundary** adapter behavior, not L1 composition.

### 4.5 Pure Chat-Only Seat

- **Story:** Thinner than Grok Bot—no file upload, no plugins, just text chat. Lasting category for minimal assistants.
- **L1:** `customer-tenant` + `human` + `chat-only-doors` (agent-chat only) + `human-guided` + runtime TBD + provider TBD.
- **Status:** Catalog card only (no runtime adapter yet).

### 4.6 Plugin-Capable Chat Seat

- **Story:** Chat + file + plugin APIs (richer than pure chat, distinct from full IDE seat).
- **L1:** `customer-tenant` + `human` + `plugin-capable-doors` (agent-chat, file-upload, plugin-api) + `human-guided` + runtime TBD.
- **Status:** Catalog card only.

### 4.7 HQ-Brokered Chat Seat

- **Story:** HQ mediates chat on behalf of the human; HQ delivers forged projection over agent-to-agent path (reach-brokered).
- **L1:** `customer-tenant` or `teamfoundry-tenant` + `hq` + `reach-brokered-doors` + `hq-observed` + `hq-a2a-forged` (commissionStyle) + runtime TBD.
- **Status:** Reserved vocabulary only (Release+).

---

## 5. Old→New Token Map

Precision renames and overload resolution.

| Old / Overloaded | New / Precise | Reason |
|------------------|---------------|--------|
| `hqOperability` **overload** (commission style + which doors) | **`commissionStyle`** (primary field name; `hqOperability` compatibility alias during certify): `hq-push-forged`/`human-claim-ucap`/`hq-a2a-forged`; **`boundaryOperator`** = who operates doors (`hq`/`human`); **`boundaryInterfaces[]`** = which doors (atoms/bundles) | Current `hqOperability` overloaded "HQ pushes config" with "which doors." Separate into commission-style (`commissionStyle`: who-verb-object naming) vs door-operator (`boundaryOperator`) vs door-inventory (`boundaryInterfaces`). Keep `hqOperability` as compatibility alias during certify. |
| Operability tokens: `managed`, `issued`, `reach-brokered` | **`hq-push-forged`** (HQ pushes forged projection onto host), **`human-claim-ucap`** (human or user agent claims/applies a UCAP), **`hq-a2a-forged`** (HQ delivers forged over agent-to-agent path) | Who-verb-object naming convention (a2a is path). Transitional alias `human-claim-kit` may appear → prefer `human-claim-ucap` in new text. |
| "Commission kit" / "kit tree" / "issued kit" (overloaded payload vs transmission vs TFY tracking) | **UCAP** (User-Commissioned Agent Pack) = customer-facing **payload** name (what used to be called commission kit). **Transmission**: single-file **UCAP archive** (e.g. `mvp5-hqops-ucap.tgz` or `<instance>-ucap.tgz`) is **primary** customer delivery. Optional **git fetch** is advanced, not the customer mental model. **TFY publish tracking** (`git-ucap-publish` contentHash + lineage) is internal TFY business. | Split concepts: **payload (UCAP)** vs **transmission (UCAP archive / `.tgz`)** vs **TFY publish ledger**. Contrast **user-commissioned** (UCAP path) vs **HQ-commissioned** (`hq-push-forged` / `hq-a2a-forged`). Contents unchanged: forged copy + runtime projections + secret-refs + claim/prove docs + lock metadata — NOT materialization CLIs. Provider id rename: `git-kit-issued` → `git-ucap-publish` (Package 5.21). |
| `featuresProvided` (adapter catch-all) | `boundaryInterfaces[]` + `runtimeCapabilities[]` | Adapters declare **boundary doors** separately from internal runtime capabilities (models, workspace, tools). Mediation checks bundles/atoms. |
| "Commercial" vs BYOI | **Tenancy** (`teamfoundry-tenant` / `customer-tenant`) + **boundary operator** + **interface bundle** | BYOI is about **tenancy** (whose infra), not a deployment class. A customer-hosted HQ-operated host uses the same L2 doors (`managed-field-doors` = HQ-operated-host doors) as TFY-hosted, just different tenancy. |
| Operability **profiles** (managed/issued) embedded in `mediate.py` | Commission-style **profiles** in placement-vocabulary JSON + `boundaryOperator` / `provePosture` as L1 composition fields | Profiles are part of shared vocabulary, not private to mediation lib. L1 recipes compose them explicitly. Use new `commissionStyle` tokens. |
| "Grok Bot" as a generic chatbot adapter | **`grokbot`** as concrete runtime adapter (not generic `chatbot`) | Product names a specific platform (Grok Bot by xAI). Cursor/OpenClaw/Hermes are also concrete; keep naming consistent. |
| Adapter **`bindings/`** folder | **`deploy-config/`** folder | Rename `runtime-adapters/{runtime}/bindings/` → `runtime-adapters/{runtime}/deploy-config/` for clarity. Current name "bindings" is vague; "deploy-config" self-documents that these are HQ deployment input configs. Package 5.21 mandatory work. During certify, symlinks acceptable; post-certify, `deploy-config/` is canonical path. |
| Adapter **`staging/`** folder | **`render-workspace/`** folder | Rename adapter ephemeral render scratchpad from `staging/` (confusing vs deployment-staging concepts) to `render-workspace/` for clarity. Adapter CLIs: `--staging` flag → `--render-workspace`. Package 5.21 mandatory work. During certify, both flags may coexist; post-certify, `--render-workspace` is canonical. |

### Script Nomenclature Alignment (Package 5.21)

**Operator-facing CLI alignment** (who-verb-object naming):

| Today's Script Filename | Normalized CLI Name | Notes |
|-------------------------|---------------------|-------|
| `deploy-managed-field.py` | **`hq-push-forged.py`** | HQ control-plane orchestrator for HQ-operated host deploys (hq-push-forged commissionStyle) |
| `issue-cursor-seat.py` / `issue-kit.py` | **`hq-issue-ucap.py`** | HQ issues a User-Commissioned Agent Pack (human-claim-ucap commissionStyle) |
| `claim-kit.py` | **`human-claim-ucap.py`** | Human/user agent claims a UCAP into a workspace |
| `validate-kit.py` | **`validate-ucap.py`** | Validates UCAP layout and safety (kit → ucap vocabulary) |
| `mediate.py` CLI | **`hq-mediate-placement.py`** | HQ placement mediation (forged × adapter × provider → compatibility outcome) |
| `publish-kit.py` (provider bin) | **`publish-ucap.py`** | Aligns with UCAP vocabulary; provider sink CLI under `git-kit-issued` |
| (future orchestrator) | **`hq-a2a-forged.py`** | HQ delivers forged projection over agent-to-agent path (reach-brokered; Release+) |

**Library module vs CLI distinction:** Library modules under `hq/hq-tools/control-plane/placement/` (e.g. `mediate.py` as Python import module) may keep short names for internal use. The **operator-facing CLI** (e.g. `hq/hq-tools/control-plane/placement/bin/mediate.py`) is the long who-verb-object form: **`hq-mediate-placement.py`**. Package 5.21 implements rename-**or-alias** (wrappers acceptable); no requirement for hard filename cut in one shot before certify.

**Library modules retain underscores:** Python library modules (`cast_constraints.py`, `commission_suite.py`, etc.) retain underscore naming per Python convention. Only operator-facing CLIs use dash-separated names.

**Provider id `git-kit-issued` → `git-ucap-publish`:** Internal implementation name tracking UCAP publish/contentHash lineage. Customer never sees provider id directly. Rename to `git-ucap-publish` aligns terminology with UCAP vocabulary (Package 5.21 mandatory work). During certify, both provider ids may coexist via symlink/alias; post-certify, `git-ucap-publish` is canonical.

---

## 6. SoT Storage: Now→Tomorrow

| Concern | File / Schema | Ownership | Change This Pass |
|---------|---------------|-----------|------------------|
| **Placement axes** (tenancy, commissionStyle, fidelity, ux) | `forge/schemas/placement-vocabulary.json` | Forge | Add `boundaryOperator`, `provePosture`, `commissionStyle` tokens (`hq-push-forged`, `human-claim-ucap`, `hq-a2a-forged`), interface bundle+atom defs; move commission-style profiles out of `mediate.py` into JSON; keep `hqOperability` as compatibility alias |
| **L2 bundles** + **L3 atoms** | `forge/schemas/placement-vocabulary.json` (expand) or new `forge/schemas/boundary-interfaces.json` | Forge | Define bundles (`managed-field-doors`, `issued-seat-doors`, `chat-only-doors`, `plugin-capable-doors`, `reach-brokered-doors`) and atoms (`host_control`, `ssh_access`, `scripted_chat`, `filesystem_write`, `ide_surface`, `agent_chat`, `file_upload`, `plugin_api`, `brokered_reach`) |
| **L0 deployment types** | `docs/deployment-types/*.md` or product-doc appendix | Product docs | Write L0 catalog cards (see §4) with UCAP terminology in product doc or under `docs/` |
| **Forged schema** (`allowedPlacements`) | `forge/schemas/forged-agent-definition.schema.json` | Forge | Keep existing; schema already at 0.4.0 with `allowedPlacements`/`forbiddenPlacements` |
| **Adapter manifest** | `hq/hq-tools/runtime-adapters/*/adapter.yaml` | HQ (adapters) | Add `boundaryInterfaces: []` field; OpenClaw/Hermes/Cursor declare their atoms/bundles; **stub** `runtime-adapters/grokbot/` with `boundaryInterfaces: [agent_chat, file_upload]`; Cursor sink note: produces UCAP |
| **Adapter folders** | `runtime-adapters/{runtime}/bindings/` and `.../staging/` | HQ (adapters) | **Mandatory renames:** `bindings/` → `deploy-config/` (HQ deployment input configs); adapter ephemeral render paths → `render-workspace/` (was `staging/`); update CLI flags `--bindings` → `--deploy-config`, `--staging` → `--render-workspace`; update all docs/examples |
| **Provider manifest** | `hq/hq-tools/deployment-providers/*/provider.json` (schema `deployment-provider.schema.json`) | HQ (providers) | **Mandatory provider id rename:** `git-kit-issued` → `git-ucap-publish` (folder + manifest `id` + all references); Update `operabilitySupported` → introduce `commissionStyleSupported` field with new tokens; keep `operabilitySupported` as compatibility alias during certify; `git-ucap-publish` note: publishes/tracks UCAPs |
| **Deployment request** | `hq/hq-tools/schemas/deployment-request.schema.json` | HQ | No schema change (request already has `selectedPlacementRowId`); examples may add comments re: L0 type + UCAP language |
| **Mediation** | `hq/hq-tools/control-plane/placement/mediate.py` | HQ | Eventual bundle/atom checks + `commissionStyle` token support; first impl may warn; plan should sequence "declare → check" |
| **Lineage schemas** | `hq/hq-tools/schemas/deploy-lineage.schema.json` / `issued-kit-lineage.schema.json` | HQ | Rename `issued-kit-lineage.schema.json` → `issued-ucap-lineage.schema.json`; update `kind` field value from `issued_seat_kit_lineage` → `issued_seat_ucap_lineage`; update all references in code/docs; `deploy-lineage.schema.json` stays as-is (distinguishes hq-push from issued-ucap) |

---

## 7. Metadata Touch List (Paths)

Files/trees to edit, with **exact paths**:

### 7.1 Vocabulary / Schema

- `forge/schemas/placement-vocabulary.json` — add `boundaryOperator`, `provePosture`, interface bundles+atoms, operability profile maps (move from `mediate.py`)
- **Option A:** expand `placement-vocabulary.json` with bundle/atom defs  
  **Option B:** new `forge/schemas/boundary-interfaces.json` (cleaner separation)  
  **Decision:** Prefer **Option A** (one shared vocab file) unless it becomes unwieldy during impl.

### 7.2 Forged Schema (Already 0.4.0)

- `forge/schemas/forged-agent-definition.schema.json` — **no change required** (already has `allowedPlacements`/`forbiddenPlacements` in schemaVersion 0.4.0)

### 7.3 Adapter Declarations

- `hq/hq-tools/runtime-adapters/openclaw/adapter.yaml` — add `boundaryInterfaces: [host_control, ssh_access, scripted_chat, operator_web_ui, operator_cli]` (or reference `managed-field-doors` bundle if mediation supports bundles); `commissionStyle.supported: [hq-push-forged]` (keep `operability.supported: [managed]` as compatibility alias during certify)
- `hq/hq-tools/runtime-adapters/hermes/adapter.yaml` — add `boundaryInterfaces: [host_control, ssh_access, scripted_chat, operator_cli]` (no web UI); `commissionStyle.supported: [hq-push-forged]` (keep `operability.supported: [managed]` alias)
- `hq/hq-tools/runtime-adapters/cursor/adapter.yaml` — add `boundaryInterfaces: [filesystem_write, ide_surface, agent_chat]` (issued-seat-doors); `commissionStyle.supported: [human-claim-ucap]` (keep `operability.supported: [issued]` alias); `materializeFiles` sink produces a **UCAP** (note in adapter YAML or README); archive wrap is primary delivery
- **NEW:** `hq/hq-tools/runtime-adapters/grokbot/adapter.yaml` (stub only)
  - `name: grokbot`, `version: 0.1.0`, `status: stub_mvp5_vocab`
  - `commissionStyle.supported: [human-claim-ucap]` (keep `operability.supported: [issued]` as compatibility alias)
  - `boundaryInterfaces: [agent_chat, file_upload]`
  - `primitives: []` (no materialize impl)
  - `notes: "Stub adapter for deployment-type vocabulary. Sink produces UCAP. Full become/claim implementation deferred to MVP6+."`

### 7.4 Provider Manifests + Provider Rename (Mandatory)

- **Rename provider folder (mandatory):** `hq/hq-tools/deployment-providers/git-kit-issued/` → `hq/hq-tools/deployment-providers/git-ucap-publish/`
- `hq/hq-tools/deployment-providers/teamfoundry-infra/provider.json` — introduce `commissionStyleSupported: [hq-push-forged]`; keep `operabilitySupported: [managed]` as compatibility alias during certify; note: assumes preprovisioned hosts
- `hq/hq-tools/deployment-providers/git-ucap-publish/provider.json` (renamed from git-kit-issued) — update manifest `id` field: `git-kit-issued` → `git-ucap-publish`; introduce `commissionStyleSupported: [human-claim-ucap]`; keep `operabilitySupported: [issued]` alias; add note: "Publishes and tracks UCAPs (User-Commissioned Agent Packs). Primary transmission: single-file UCAP archive (`.tgz`); optional git fetch; contentHash + lineage tracking."
- Update provider sink names in `provider.json` and implementation files:
  - `commit_locked_commission_kit` → `commit_locked_ucap` (aligns with UCAP vocabulary; internal provider sink contract)
- Update `hq/hq-tools/schemas/deployment-provider.schema.json` to include optional `commissionStyleSupported` field (array of tokens); `operabilitySupported` remains as compatibility alias
- **Update all references to old provider id:** Search codebase for `git-kit-issued` string and update to `git-ucap-publish` in: adapter manifests (cursor adapter), lineage schemas, deploy scripts, inventory files, docs, examples

### 7.5 Adapter Folder Renames (Mandatory)

**`bindings/` → `deploy-config/` for all runtime adapters:**

- Rename `hq/hq-tools/runtime-adapters/openclaw/bindings/` → `deploy-config/`
- Rename `hq/hq-tools/runtime-adapters/hermes/bindings/` → `deploy-config/`
- Rename `hq/hq-tools/runtime-adapters/cursor/bindings/` → `deploy-config/`
- Rename `hq/hq-tools/runtime-adapters/grokbot/bindings/` → `deploy-config/` (if created during stub)
- Update all adapter CLI scripts: `--bindings` flag → `--deploy-config`
- Update all example invocations, README files, and docs referencing `bindings/` paths

**`staging/` → `render-workspace/` for adapter ephemeral render paths:**

- Rename `hq/ops/runtime/openclaw/staging/` → `render-workspace/`
- Rename `hq/ops/runtime/hermes/staging/` → `render-workspace/`
- Rename `hq/ops/runtime/cursor/staging/` → `render-workspace/` (if exists)
- Update all adapter CLI scripts: `--staging` flag → `--render-workspace`
- Update `shared/artifact_stamp.py` if it references staging paths
- Update all example invocations, README files, and docs referencing `staging/` paths
- Update `.gitignore` patterns if staging paths are ignored

### 7.6 Mediation

- `hq/hq-tools/control-plane/placement/mediate.py` — eventually check `boundaryInterfaces` bundles/atoms; **first impl** may warn-only; sequence: "declare vocabulary → adapters declare → mediation checks"

### 7.7 Examples

- `hq/hq-tools/control-plane/placement/examples/deployment-request.*.json` — add comments noting L0 type for each request

### 7.8 Lineage Schemas

- Rename `hq/hq-tools/schemas/issued-kit-lineage.schema.json` → `issued-ucap-lineage.schema.json`
- Update `kind` field enum value from `issued_seat_kit_lineage` → `issued_seat_ucap_lineage`
- Update all code references to the schema file name and `kind` value (search `issued-kit-lineage` / `issued_seat_kit_lineage` across `hq/hq-tools/`)
- `deploy-lineage.schema.json` stays as-is (distinguishes hq-push-forged from issued-ucap lineage)

### 7.9 Forged Agents (Minimal Touch)

- `forge/ops/agents-forged/mvp3/forged-agent.json` — no schema change (already has `allowedPlacements`)
- `forge/ops/agents-forged/mvp5-hqops/forged-agent.json` — no schema change

### 7.10 Product Documentation

- `docs/TeamFoundry-Product-Documentation.md` — **major edit** (see §Deliverable 2 below); update all references to `git-kit-issued` → `git-ucap-publish`, `bindings/` → `deploy-config/`, `staging/` → `render-workspace/`

### 7.11 Roadmap

- `docs/TeamFoundry-Product-Roadmap.md` — **add MVP5 vocabulary+certify section** at end of MVP5 (see §Deliverable 3 below)

### 7.12 Test Plan (Link/Header Updates Only)

- `docs/MVP5-Temporary-Test-Plan.md` — **no full rewrite**; update only if small naming/pointer changes help (e.g. gateway HA → GW section header, placement → include L0 language)

---

## 8. Work Packages (Sequenced)

### Package 5.17 — Docs + L0 Catalog

**Deliverables:**

1. **This refactor plan** (`docs/MVP5-Deployment-Vocabulary-Refactor-Plan.md`)
2. **Product doc** major edit (see §Deliverable 2)
3. **Roadmap** MVP5 section tree (see §Deliverable 3)
4. **L0 deployment-type cards** (in product doc or `docs/deployment-types/`)

**Acceptance:**

- [ ] Refactor plan exists and is actionable for a cloud agent implementing packages 5.18+
- [ ] Product doc declaratively describes post-refactor MVP5 deployment/portability model (not "we will someday")
- [ ] Roadmap has self-contained MVP5-end section tree for this refactor
- [ ] L0 catalog (7 types) written as product truth, not aspirational roadmap

**Evidence:** commit SHA on `mvp5-vocabandcertify`; file paths

---

### Package 5.18 — Vocabulary + Schema

**Deliverables:**

1. Expand `forge/schemas/placement-vocabulary.json`:
   - Add `boundaryOperator` enum (`hq`, `human`)
   - Add `provePosture` enum (`hq-observed`, `human-guided`, `attest-capable`)
   - Add interface **bundles** (`managed-field-doors`, `issued-seat-doors`, `chat-only-doors`, `plugin-capable-doors`, `reach-brokered-doors`)
   - Add interface **atoms** (`host_control`, `ssh_access`, `scripted_chat`, `operator_web_ui`, `operator_cli`, `filesystem_write`, `ide_surface`, `agent_chat`, `file_upload`, `plugin_api`, `brokered_reach`)
   - Move operability **profile maps** from `mediate.py` `OPERABILITY_PROFILES` into JSON (keep both commission-style + boundary-operator + prove-posture as separate fields in the profile map)
2. Update `hq/hq-tools/schemas/deployment-provider.schema.json`:
   - Add optional `commissionStyleSupported` field (array of commission-style tokens)
   - Keep `operabilitySupported` field as compatibility alias
3. Rename `hq/hq-tools/schemas/issued-kit-lineage.schema.json` → `issued-ucap-lineage.schema.json`:
   - Update `kind` field enum from `issued_seat_kit_lineage` → `issued_seat_ucap_lineage`
   - Update all references in code/docs (search `issued-kit-lineage`, `issued_seat_kit_lineage`)
4. Git add + commit

**Acceptance:**

- [ ] `placement-vocabulary.json` validates as JSON Schema
- [ ] Bundles + atoms defined with descriptions
- [ ] Operability profiles moved from Python dict into JSON
- [ ] Old `OPERABILITY_PROFILES` in `mediate.py` can reference the JSON (or keep a compatibility shim during transition)
- [ ] `deployment-provider.schema.json` includes optional `commissionStyleSupported` field
- [ ] `issued-kit-lineage.schema.json` renamed to `issued-ucap-lineage.schema.json` with updated `kind` value
- [ ] All code references to old schema name/kind updated

**Compatibility:** Alias `hqOperability` → `boundaryOperator`+`commissionStyle` during certify if needed; full cutover after tests green.

**Evidence:** commit SHA; schema valid

---

### Package 5.19 — Adapter Declarations + Grokbot Stub

**Deliverables:**

1. Add `boundaryInterfaces: []` and `commissionStyle.supported: []` to OpenClaw/Hermes/Cursor `adapter.yaml`
2. Create `hq/hq-tools/runtime-adapters/grokbot/` stub:
   - `adapter.yaml` (see §7.3)
   - `README.md` noting stub status + full impl deferred to MVP6+
   - **No** `bin/materialize.py` (primitives list empty or stub-only)
3. Update adapter schema (if needed) to include `boundaryInterfaces` and `commissionStyle` fields

**Acceptance:**

- [ ] OpenClaw `boundaryInterfaces: [host_control, ssh_access, scripted_chat, operator_web_ui, operator_cli]`; `commissionStyle.supported: [hq-push-forged]` (keep `operability.supported: [managed]` alias)
- [ ] Hermes `boundaryInterfaces: [host_control, ssh_access, scripted_chat, operator_cli]`; `commissionStyle.supported: [hq-push-forged]` (keep `operability.supported: [managed]` alias)
- [ ] Cursor `boundaryInterfaces: [filesystem_write, ide_surface, agent_chat]`; `commissionStyle.supported: [human-claim-ucap]` (keep `operability.supported: [issued]` alias); note: sink produces UCAP
- [ ] Grokbot stub `boundaryInterfaces: [agent_chat, file_upload]`
- [ ] Grokbot `status: stub_mvp5_vocab`, `commissionStyle.supported: [human-claim-ucap]` (keep `operability.supported: [issued]` alias)
- [ ] Grokbot README states: "Stub adapter for deployment-type vocabulary only. Sink produces UCAP (User-Commissioned Agent Pack). Full become/claim implementation (package self-adoption, chat surface, file-upload enactment) deferred to MVP6+."

**Evidence:** adapter YAML files, commit SHA

---

### Package 5.20 — Mediation Bundle Checks

**Deliverables:**

1. Update `hq/hq-tools/control-plane/placement/mediate.py`:
   - Load placement-vocabulary JSON (bundles+atoms)
   - Check adapter `boundaryInterfaces[]` against forged placement row's required/licensed interfaces (if placement rows later reference bundles/atoms explicitly—or this is a **soft check only** in first impl)
   - **First impl option:** warn-only if adapter lacks a required interface, then require after certify green
   - Preserve existing operability/tenancy checks

**Acceptance:**

- [ ] Mediation loads vocabulary JSON
- [ ] Adapter `boundaryInterfaces` field read (if present)
- [ ] Warn or check bundles/atoms (implementation choice: warn-first is safer)
- [ ] Existing placement mediation tests still pass

**Compatibility:** Defer hard "incompatible if missing interface" until adapters are all declared + tests green; warn-only logs during certify.

**Evidence:** mediation code change, self-check green, commit SHA

---

### Package 5.21 — Script Nomenclature + Provider Sinks + Folder Renames

**Deliverables:**

1. Rename or alias operator-facing HQ CLIs with who-verb-object naming (see §5 Script Nomenclature Alignment table):
   - `deploy-managed-field.py` → **`hq-push-forged.py`** (or alias/wrapper; managed-field orchestrator)
   - `issue-cursor-seat.py` / `issue-kit.py` → **`hq-issue-ucap.py`** (UCAP issuer)
   - `claim-kit.py` → **`human-claim-ucap.py`** (user claims UCAP)
   - `validate-kit.py` → **`validate-ucap.py`** (UCAP validator; kit → ucap vocabulary)
   - `mediate.py` CLI → **`hq-mediate-placement.py`** (placement mediation; library module `mediate.py` may stay short for imports)
   - `publish-kit.py` (provider bin) → **`publish-ucap.py`** (aligns with UCAP vocabulary)
   - Future: **`hq-a2a-forged.py`** (reach-brokered; Release+)
2. Distinguish **library module** (e.g. `hq/hq-tools/control-plane/placement/mediate.py` for Python import) from **operator CLI** (e.g. `hq/hq-tools/control-plane/placement/bin/hq-mediate-placement.py`). Short module names acceptable internally; long CLI names are the operator surface.
3. Package 5.21 = rename-**or-alias** (wrappers OK); no requirement for hard filename cut in one shot before certify.
4. **Provider id rename:** `git-kit-issued` → **`git-ucap-publish`** (mandatory):
   - Rename folder `deployment-providers/git-kit-issued/` → `deployment-providers/git-ucap-publish/`
   - Update `provider.json` manifest `id` field: `git-kit-issued` → `git-ucap-publish`
   - Update all references: adapter manifests (Cursor adapter), lineage schemas, deploy scripts, docs
   - Update provider sink name: `commit_locked_commission_kit` → **`commit_locked_ucap`** (aligns with UCAP vocabulary; internal provider sink contract)
   - During certify: symlink old→new provider folder acceptable; post-certify: `git-ucap-publish` is canonical
5. **Adapter folder renames** (mandatory):
   - **`bindings/` → `deploy-config/`:** Rename `runtime-adapters/{runtime}/bindings/` → `runtime-adapters/{runtime}/deploy-config/` for all adapters (openclaw, hermes, cursor, grokbot stub). Update all adapter CLI `--bindings` flags → `--deploy-config`. Update example paths, docs, README references. During certify: symlinks or dual-flag support acceptable; post-certify: `deploy-config/` and `--deploy-config` are canonical.
   - **`staging/` → `render-workspace/`:** Rename adapter ephemeral render paths. Update adapter CLI `--staging` flags → `--render-workspace`. Update `hq/ops/runtime/{runtime}/staging/` → `hq/ops/runtime/{runtime}/render-workspace/`. Update docs, examples, artifact-stamp scripts. During certify: dual-flag support acceptable; post-certify: `render-workspace/` and `--render-workspace` are canonical.
6. Audit `deploy-managed-field.py`, `issue-cursor-seat.py`, `mediate.py` for "operability" overload → add comments/docstrings clarifying `hqOperability` = commission workflow, `boundaryOperator` = door operator
7. Update CLI help strings (if exposed to operator) with L0 deployment-type language where useful
8. Deployment-request examples: add comments mapping request → L0 type

**Acceptance:**

- [ ] Operator-facing CLI names align with who-verb-object table (§5): `hq-push-forged.py`, `hq-issue-ucap.py`, `human-claim-ucap.py`, `validate-ucap.py`, `hq-mediate-placement.py`, `publish-ucap.py`
- [ ] Library modules under `control-plane/placement/` may keep short names for import (e.g. `mediate.py` as module); Python library modules (`cast_constraints.py`, `commission_suite.py`, etc.) retain underscore naming
- [ ] **Provider id renamed:** `git-kit-issued` → `git-ucap-publish` (folder, manifest `id`, all references updated)
- [ ] **Provider sink renamed:** `commit_locked_commission_kit` → `commit_locked_ucap`
- [ ] **Adapter folder `bindings/` → `deploy-config/`** for all adapters (openclaw, hermes, cursor, grokbot); CLI flags `--bindings` → `--deploy-config`; all docs/examples updated
- [ ] **Adapter folder `staging/` → `render-workspace/`** for all adapters; CLI flags `--staging` → `--render-workspace`; `hq/ops/runtime/{runtime}/staging/` → `render-workspace/`; all docs/examples updated
- [ ] Code comments distinguish commission-workflow (`commissionStyle` / `hqOperability` compat alias) from boundary-operator
- [ ] CLI help or examples reference L0 types (e.g. "TFY-hosted HQ-operated host", "Cursor issued seat", "hq-push-forged commissionStyle")
- [ ] Rename or wrapper approach documented in commit message

**Evidence:** code diff, commit SHA, updated CLI invocations in docs

---

### Package 5.22 — Certify Against Test Plan

**Deliverables:**

1. Run **Pass 1** (Jeff + Grok Bot paired session) of [`MVP5-Temporary-Test-Plan.md`](./MVP5-Temporary-Test-Plan.md) on `mvp5-vocabandcertify` branch:
   - P1-GW (LiteLLM gateway HA smoke + liveliness)
   - P1-A (placement checks: mvp3, mvp5-hqops, mediate OC/Hermes/Cursor, forbidden row)
   - P1-B (HQ-operated host: inventory, deploy dry-run + live OC+Hermes, HQ smoke/suite)
   - P1-C (issue Cursor seat: dry-run, issue+lock, validate, claim, human-guided prove)
2. Gate: Pass 1 green → restore compute (or provision new LXC) → Run **Pass 2** (Jeff in Cursor IDE with claimed mvp5-hqops seat as HQ agent)
3. Evidence: two-pass receipts, lineage, suite JSON, operator `INSPECT.md` per test-plan §Evidence pack
4. Commit evidence under `evidence/mvp5-vocabandcertify/` (or `evidence/mvp5/pass1/`, `evidence/mvp5/pass2/`)

**Acceptance:**

- [ ] Pass 1: all steps green (GW, A1–A6, B1–B13, C1–C9)
- [ ] Pass 2: all steps green (same HQ CLIs invoked by agent)
- [ ] No secrets in lineage/kit/suite JSON
- [ ] BYOI noted as tenancy (not "Cursor class")
- [ ] Gateway HA: field agents pin `tfy/commission`, not discrete model ids
- [ ] Baselines after live field: HQ `commission-smoke` + `commission-suite` on OC+Hermes

**Evidence:** `evidence/mvp5-vocabandcertify/` tree; operator `INSPECT.md` with step-by-step pass/fail; commit SHA

---

### Package 5.23 — Merge to Main (Exit Gate)

**Deliverables:**

1. Review certify evidence (Package 5.22)
2. Confirm `mvp5-vocabandcertify` branch is coherent + tests green
3. Merge `mvp5-vocabandcertify` → `main` (PR optional; direct push acceptable for sole dev on sandbox)
4. Tag or note in roadmap: "MVP5 vocab+certify COMPLETE"

**Acceptance:**

- [ ] Two-pass test plan green on `mvp5-vocabandcertify`
- [ ] Product doc + roadmap reflect post-refactor MVP5 end-state
- [ ] `main` updated with vocabulary changes
- [ ] Roadmap MVP5 status reflects true exit (not "COMPLETE" without certify)

---

## 9. Compatibility / Alias Strategy

### During Implementation (Packages 5.17–5.21)

- Keep **aliases** in code: `hqOperability` stays as the commission-workflow field; introduce `boundaryOperator` + `provePosture` as **new fields** in L1 recipes (not a breaking schema change for forged/adapter/provider files until they opt in).
- Mediation: read both old (`operability.supported`) and new (`boundaryInterfaces[]`) from adapters; warn if new field missing, don't break.

### During Certify (Package 5.22)

- Tests should exercise **new vocabulary** (L0 types, boundary operator, interface bundles/atoms in comments/docs).
- Mediation may still use **old schema fields** (no schema-breaking changes mid-certify).

### After Certify Green (Package 5.23+)

- Schema **version bump** (e.g. forged `schemaVersion` 0.5.0 if `boundaryOperator` becomes required).
- Deprecate overloaded `hqOperability` usage in comments; finalize `boundaryOperator` as the L1 composition field.
- Full cutover: all adapters declare `boundaryInterfaces[]`, mediation checks bundles/atoms without compatibility shim.

---

## 10. Test / Certify Pointers

### Two-Pass Plan

**Normative ref:** [`MVP5-Temporary-Test-Plan.md`](./MVP5-Temporary-Test-Plan.md)

### What Must Be Re-Checked After Rename

1. **Gateway HA** (P1-GW / P2-GW): `tfy/commission` virtual smoke + liveliness; field agents must pin that virtual, not discrete model fallback chains.
2. **Placement** (P1-A / P2-A): cast-constraint checks + mediation (OC/Hermes/Cursor compatible, forbidden row incompatible) under new vocabulary.
3. **HQ-operated host** (P1-B / P2-B): inventory assume, deploy dry-run + live OC+Hermes, HQ `commission-smoke` + `commission-suite` (L0–L3 probes), optional pin check.
4. **Issued Cursor seat** (P1-C / P2-C): issue+validate kit, claim into vanilla project, human-guided prove, monorepo refuse.
5. **Pass 2 honesty:** agent tool transcript must show **HQ CLIs** (not selfcheck wrappers, not host-chat substitutes).

### Evidence Package Structure

```
evidence/mvp5-vocabandcertify/
├── pass1/
│   ├── INSPECT.md               # Operator step-by-step pass/fail
│   ├── gateway-smoke.txt
│   ├── mediate-mvp3-*.json      # A1–A6 outputs
│   ├── inventory-list.json      # B1
│   ├── lineage-*.json           # B4–B6, B9
│   ├── suite-oc05-pass1.json    # B8
│   ├── suite-hermes01-pass1.json # B11
│   ├── issued-lineage-*.json    # C1–C2
│   ├── lock.json (kit)          # C2
│   └── claim-receipt.json       # C7 (project A)
├── pass2/
│   ├── INSPECT.md
│   ├── (same structure as pass1 with -pass2 suffixes)
│   └── hq-cli-excerpts.md       # Agent tool-call transcripts showing HQ CLIs
└── README.md                    # Evidence summary + pass/fail
```

---

## 11. Explicit Cloud Agent Task Checklist (Per Package)

### Package 5.17 (Docs + L0)

- [ ] Create `docs/MVP5-Deployment-Vocabulary-Refactor-Plan.md` (this file)
- [ ] Edit `docs/TeamFoundry-Product-Documentation.md` (see §Deliverable 2)
- [ ] Edit `docs/TeamFoundry-Product-Roadmap.md` (see §Deliverable 3)
- [ ] Write L0 deployment-type catalog (7 types) in product doc or under `docs/deployment-types/`
- [ ] Cross-link: refactor plan ↔ product doc ↔ roadmap ↔ test plan
- [ ] Commit + push to `mvp5-vocabandcertify`

### Package 5.18 (Vocabulary + Schema)

- [ ] Expand `forge/schemas/placement-vocabulary.json` (boundary operator, prove posture, bundles, atoms, operability profiles)
- [ ] Validate JSON Schema
- [ ] Update `deployment-provider.schema.json` with optional `commissionStyleSupported` field
- [ ] Rename `issued-kit-lineage.schema.json` → `issued-ucap-lineage.schema.json`
- [ ] Update `kind` field from `issued_seat_kit_lineage` → `issued_seat_ucap_lineage`
- [ ] Update all code/doc references to old schema name and kind value
- [ ] Commit + push

### Package 5.19 (Adapter Declarations + Grokbot Stub)

- [ ] Add `boundaryInterfaces: []` to `openclaw/adapter.yaml`
- [ ] Add `boundaryInterfaces: []` to `hermes/adapter.yaml`
- [ ] Add `boundaryInterfaces: []` to `cursor/adapter.yaml`
- [ ] Create `grokbot/adapter.yaml` stub (see §7.3)
- [ ] Create `grokbot/README.md` (stub status note)
- [ ] Commit + push

### Package 5.20 (Mediation Bundle Checks)

- [ ] Update `mediate.py` to load vocabulary JSON
- [ ] Read adapter `boundaryInterfaces[]` field
- [ ] Warn or check bundles/atoms (warn-first safer)
- [ ] Preserve existing operability/tenancy checks
- [ ] Run self-check, ensure green
- [ ] Commit + push

### Package 5.21 (Script Nomenclature + Provider Sinks + Folder Renames)

- [ ] Rename or alias CLIs: `hq-push-forged.py`, `hq-issue-ucap.py`, `human-claim-ucap.py`, `validate-ucap.py`, `hq-mediate-placement.py`, `publish-ucap.py`
- [ ] Distinguish library modules (short names, underscores) from operator CLIs (long who-verb-object, dashes)
- [ ] **Provider id rename (mandatory):** `git-kit-issued` → `git-ucap-publish` (folder, manifest, all references)
- [ ] **Provider sink rename:** `commit_locked_commission_kit` → `commit_locked_ucap`
- [ ] **Adapter folder renames (mandatory):**
  - [ ] `bindings/` → `deploy-config/` for all adapters (openclaw, hermes, cursor, grokbot); update CLI flags `--bindings` → `--deploy-config`
  - [ ] `staging/` → `render-workspace/` for all adapters; update CLI flags `--staging` → `--render-workspace`; rename `hq/ops/runtime/{runtime}/staging/` → `render-workspace/`
- [ ] Audit `deploy-managed-field.py`, `issue-cursor-seat.py`, `mediate.py` for operability overload
- [ ] Add code comments: `hqOperability` = commission workflow, `boundaryOperator` = door operator
- [ ] Update CLI help/examples with L0 language
- [ ] Deployment-request examples: add L0 type comments
- [ ] Commit + push

### Package 5.22 (Certify)

- [ ] Run Pass 1 (Jeff + Grok Bot pairing): all P1-GW, P1-A1–A6, P1-B1–B13, P1-C1–C9
- [ ] Record evidence under `evidence/mvp5-vocabandcertify/pass1/`
- [ ] Restore/provision compute (human HQ operator task)
- [ ] Run Pass 2 (Jeff in Cursor IDE with claimed mvp5-hqops agent on live TFY infra): all P2-GW, P2-A, P2-B, P2-C
- [ ] Record evidence under `evidence/mvp5-vocabandcertify/pass2/`
- [ ] Write `INSPECT.md` per test plan
- [ ] Commit evidence + push

### Package 5.23 (Merge to Main)

- [ ] Review certify evidence
- [ ] Confirm all tests green
- [ ] Merge `mvp5-vocabandcertify` → `main` (or PR if preferred)
- [ ] Tag/note: "MVP5 vocab+certify COMPLETE"
- [ ] Update roadmap MVP5 status if needed

---

## 12. Out of Scope This Pass

- Full grokbot claim/become (MVP6+)
- PACS integration (MVP6)
- Live A2A / Temporal workflows (MVP7/MVP8)
- Proxmox create/destroy (Release R2.6)
- Rewriting all spiral evidence docs (preserve MVP3–5 journals as provenance)
- Alfred naming (MVP6 Gate B)

---

## 13. Cross-References

- **Product doc (landing):** [`TeamFoundry-Product-Documentation.md`](./TeamFoundry-Product-Documentation.md) — including **Glossary** section (normative definitions for coding agents)
- **Roadmap (flight plan):** [`TeamFoundry-Product-Roadmap.md`](./TeamFoundry-Product-Roadmap.md)
- **Test plan (certify):** [`MVP5-Temporary-Test-Plan.md`](./MVP5-Temporary-Test-Plan.md)
- **Placement vocabulary schema:** `forge/schemas/placement-vocabulary.json`
- **Forged schema:** `forge/schemas/forged-agent-definition.schema.json` (already 0.4.0)
- **Deployment provider schema:** `hq/hq-tools/schemas/deployment-provider.schema.json`
- **Mediation lib:** `hq/hq-tools/control-plane/placement/mediate.py`
- **Adapters:** `hq/hq-tools/runtime-adapters/{openclaw,hermes,cursor,grokbot}/adapter.yaml`

---

**End of refactor plan.** Implementers: read this document end-to-end before starting Package 5.17.
