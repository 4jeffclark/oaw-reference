# oaw-reference — agent notes

- This repository is an **OAW instance**, not the OS. Set `OAW_INSTANCE_ROOT`
  to this checkout and `OAW_OS_ROOT` to a pinned Open Agent Workbench clone.
- Operator brand is `name` in `oaw.instance.yaml`. Do not hardcode a product
  or tenant display name in new prose.
- Casts, forged definitions, inventory, and bindings live here. HQ tooling
  lives in the OS (`hq/hq-tools`).
- Do not create/destroy compute. Humans add/retire inventory rows.
- Do not commit secrets, live inventory, Pass 1 evidence, or personal data.
- Early forged agents keep spiral ids (`mvp3`, `mvp5-hqops`). Do not name them
  Alfred until MVP6 Gate B.
- Rejected terms: UCAP, ingots, Catalog → Bench → Operations.
