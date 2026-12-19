# Hermes  ·  Sysadmin Cheat Sheet

OAW managed field runtime  ·  hq/hq-tools/runtime-adapters/hermes  ·  compiled Sep 2026  ·  verify against host pin

**Mental model:** Hermes is a **CLI-first** employee runtime. Same forged archetype as OpenClaw (baseline), different adapter. **No required Hermes daemon.** Profile under `~/.hermes/profiles/<name>`. Official `install.sh` only. **Forbidden on managed path:** `hermes claw migrate`. Overwrite seeded `SOUL.md` **before** first chat or the persona sticks wrong.

## 1. Sandbox hosts

| Host | Role |
|------|------|
| runtime-01 | baseline baseline (preserve) |
| runtime-02 / runtime-03 | Spares / expansion |
| Pin | Hermes Agent **v0.19.0 (2026.7.20)** — `hq/hq-docs/reference-configs/field-agents/runtime-01-versions.txt` |

## 2. Key paths

| Path | Role |
|------|------|
| `/home/agent1/.hermes/hermes-agent` | Install tree (git method) |
| `~/.hermes/profiles/baseline/` | Profile home: `SOUL.md`, `AGENTS.md`, config, `.env` |
| `~/.ssh/oaw-access`, `~/.ssh/config` | Connectivity enactment |

No Hermes system unit. Ignore leftover OpenClaw user-unit crash-loops on hermes hosts.

## 3. Secrets that will ruin your weekend

| Item | Rule |
|------|------|
| Profile `.env` API key | Injected by adapter; never commit |
| OpenBao SSH inject | Same as OpenClaw — sealed OpenBao blocks materialize |
| Using `hermes claw migrate` | Breaks managed OAW path — do not |

## 4. Adapter CLI

```text
python hq/hq-tools/runtime-adapters/hermes/bin/materialize.py <verb> \
  --forged <path> --bindings <path> [--staging <path>]
```

| Verb | Role |
|------|------|
| `render-staging` | SOUL.md + AGENTS.md + cli-plan |
| `install-runtime` | Official install.sh |
| `materialize-instance` | Install + connectivity + configure + files |
| `validate-runtime` | `hermes doctor` |
| `commission-smoke` / `commission-suite` | Same forge marker / suite as OpenClaw |
| `interview-agents` | Comparative interviews |
| `show-host-checklist` | Operator notes for the target host |
| `show-operator-surface` | Degraded “Control UI” → CLI/doctor notes |
| `materialize-all` | Full pipeline + receipt |
| `export-state` / `import-state` | Stub exit 3 |

## 5. Proven rematerialize (hq-host)

```bash
cd "$OAW_INSTANCE_ROOT"
cp hq/hq-tools/runtime-adapters/hermes/bindings/hq-host.local.runtime-01.baseline.example.json \
   hq/hq-tools/runtime-adapters/hermes/bindings/hq-host.local.runtime-01.baseline.json
# OpenBao unsealed
python3 "$OAW_OS_ROOT/hq/hq-tools/runtime-adapters/hermes/bin/materialize.py" materialize-all \
  --forged forge/ops/agents-forged/baseline/forged-agent.json \
  --bindings hq/hq-tools/runtime-adapters/hermes/bindings/hq-host.local.runtime-01.baseline.json \
  --staging hq/ops/runtime/hermes/staging/baseline-runtime-01
```

Bindings pin: LiteLLM `oaw/commission` (≥64K-capable backends preferred). Default materialize disables **all** toolsets in `DEFAULT_DISABLE_TOOLSETS` including **`file` and `terminal`** (`hermes/lib/render.py`) so small models do not invent tool JSON — override only via binding `hermes.disableToolsets` if you intentionally widen.

## 6. Field CLI

```bash
export PATH="$HOME/.local/bin:$PATH"
hermes doctor
hermes profile use baseline
hermes -p baseline chat -Q -q 'Reply with exactly: ok'
```

Marker: `OAW baseline forged-context marker` via adapter commission verbs.

## 7. Ops rules

| Rule | Why |
|------|-----|
| SOUL before first chat | Seeded default otherwise wins |
| No `claw migrate` | Managed path is adapter-only |
| Prefer `oaw/commission` | Gateway HA; Hermes suite needs context window |
| Default toolsets off (incl. file+terminal) | Matches `DEFAULT_DISABLE_TOOLSETS` in render.py — product Appendix B may lag |
| Rematerialize > hand-edit | Config YAML is adapter output |

## 8. On-call runbook (short)

| Symptom | Look at |
|---------|---------|
| Wrong persona / missing marker | Rematerialize; was SOUL written before first chat? |
| Invented tool JSON / empty replies | Toolsets not disabled; model too small; switch virtual |
| `hermes doctor` fails | Install path; profile; PATH |
| SSH / connectivity | OpenBao sealed; peers in bindings |
| Crash-loop openclaw-gateway unit | Disable leftover template unit — not Hermes |

**Incident packet:** Hermes version (`runtime-01-versions.txt` shape), profile name, binding model id, LiteLLM smoke, OpenBao sealed?, last materialize receipt.

## 9. Hierarchy to remember

Same forge as OpenClaw → Hermes bindings → adapter → profile workspace. Portability proof = commission suite + guided human interview, not suite receipts alone.

**Sources:** `hq/hq-tools/runtime-adapters/hermes/README.md`; Appendix Implementation.B (+ B.6); `capability-profile.md`, `degradation-matrix.md`; evidence `hq/hq-tools/runtime-adapters/hermes/evidence/`.
