# oaw-reference

Community **reference instance** of [Open Agent Workbench](https://github.com/4jeffclark/openagentworkbench).

The operator brand is the top-level `name` field in [`oaw.instance.yaml`](oaw.instance.yaml)
(currently `oaw-reference`). This tree holds example casts, forged definitions,
compute inventory, adapter bindings, and HQ workspace layout. It does **not**
contain the OS: clone Open Agent Workbench separately and point tools at it.

Site: [openagentworkbench.org](https://openagentworkbench.org). License: [Apache-2.0](LICENSE).

## Consume the OS

```bash
git clone https://github.com/4jeffclark/openagentworkbench
git -C openagentworkbench checkout a6c0a394d5894f6a14859558d382810e831f1beb
export OAW_OS_ROOT=$PWD/openagentworkbench
export OAW_INSTANCE_ROOT=$PWD
python "$OAW_OS_ROOT/hq/hq-tools/lib/paths.py"
python "$OAW_OS_ROOT/hq/hq-tools/control-plane/placement/examples/selfcheck.py"
python "$OAW_OS_ROOT/hq/hq-tools/control-plane/deploy/examples/selfcheck.py"
python "$OAW_OS_ROOT/hq/hq-tools/control-plane/deploy/examples/selfcheck-track-c.py"
```

[openagentworkbench](https://github.com/4jeffclark/openagentworkbench) is the
**OS** (`OAW_OS_ROOT`): schemas, adapters, providers, and HQ tools.
[portableagentcommons](https://github.com/4jeffclark/portableagentcommons) is
the standalone **PAC** repository — it is not vendored under `pac/` in the OS
or in this instance. Pin is recorded in `oaw.instance.yaml`. The OS repository
may be private; operators who cannot clone it still have this instance as a
layout example.

Example inventory uses RFC 5737 documentation addresses (`192.0.2.0/24`) and
the customer name `example-operator`. Copy
`hq/ops/compute/compute-inventory.csv` to a gitignored local file before
pointing tools at real hosts.

## Layout

| Path | Role |
|------|------|
| `oaw.instance.yaml` | Instance marker + OS pin + operator `name` |
| `foundry/ops/casts/` | Example `oaw-employee` and `oaw-hqops` casts |
| `forge/ops/agents-forged/` | Example `baseline` / `hqops` (and stub) forged definitions |
| `hq/ops/` | Inventory, lineage, health-check stubs |
| `hq/hq-tools/runtime-adapters/*/bindings/` | Example bindings (no secrets) |
| `docs/MVP5-Temporary-Test-Plan.md` | Certify plan for current identifiers |
| `docs/pending-vocabulary-review/` | Historical plan docs; vocabulary under review |

Pass 1 live-test evidence is **not** committed here. See
[`docs/evidence/mvp5/README.md`](docs/evidence/mvp5/README.md).

Rejected vocabulary (do not reintroduce as product language): UCAP, ingots,
Catalog → Bench → Operations.
