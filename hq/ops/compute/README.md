# compute

OAW Compute concerns owned by HQ: host inventory consult + status maintenance, deploy prerequisites.

**MVP:** humans create LXC containers and add/retire rows in `compute-inventory.csv`. HQ automation assumes hosts from inventory and may update status / agent-slot occupancy. Hypervisor (Proxmox) create/destroy is deferred to Release.

Not a runtime-adapter pathway.

This file is an **example** topology using RFC 5737 addresses (`192.0.2.0/24`) and `example-operator`. Copy to a gitignored `compute-inventory.local.csv` for a real LAN.
