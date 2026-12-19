# oaw-reference — agent notes

- This repository is an **OAW instance**, not the OS. Set `OAW_INSTANCE_ROOT`
  to this checkout and `OAW_OS_ROOT` to a pinned
  [openagentworkbench](https://github.com/4jeffclark/openagentworkbench) clone
  (`oaw.os.yaml`). Operator brand is `name` in `oaw.instance.yaml`. Do not
  hardcode a product or tenant display name in new prose.
- Casts, forged definitions, inventory, and bindings live here. HQ tooling
  lives in the OS (`hq/hq-tools`).
- [portableagentcommons](https://github.com/4jeffclark/portableagentcommons) is
  the standalone PAC repository (`pabs/`, `pasw/`). Do not vendor it here.
- Do not create/destroy compute. Humans add/retire inventory rows.
- Do not commit secrets, live inventory, Pass 1 evidence, or personal data.
- Early forged agents keep spiral ids (`baseline`, `hqops`). Do not name them
  Alfred until MVP6 Gate B. Inventory row `alfred-host` is the POC Alfred
  runtime (preserve).
- Rejected terms: UCAP, ingots, Catalog → Bench → Operations. In prose, name
  the behaviors standard PABS (not PACS).
