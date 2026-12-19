# Read-only gateway-host host checks (units, headroom, catalog drift).
# shellcheck shell=bash
# shellcheck disable=SC2154

section "gateway"

if oaw_ssh "systemctl is-active ${OLLAMA_SERVICE}"; then
  ollama_state="${OAW_SSH_OUT}"
else
  ollama_state="${OAW_SSH_OUT:-ssh_failed}"
fi
if [[ "${ollama_state}" == "active" ]]; then
  check "GW-01" "ollama.service active" "active" "${ollama_state}" "pass"
else
  check "GW-01" "ollama.service active" "active" "${ollama_state}" "fail"
fi

if oaw_ssh "systemctl is-active ${LITELLM_SERVICE}"; then
  litellm_state="${OAW_SSH_OUT}"
else
  litellm_state="${OAW_SSH_OUT:-ssh_failed}"
fi
if [[ "${litellm_state}" == "active" ]]; then
  check "GW-02" "litellm.service active" "active" "${litellm_state}" "pass"
else
  check "GW-02" "litellm.service active" "active" "${litellm_state}" "fail"
fi

disk_actual="unread"
if oaw_ssh "df -P / | awk 'NR==2 { gsub(/%/,\"\",\$5); print \$5 }'"; then
  disk_actual="${OAW_SSH_OUT}"
  if [[ "${disk_actual}" =~ ^[0-9]+$ ]]; then
    if [[ "${disk_actual}" -ge "${DISK_WARN_PCT}" ]]; then
      check "GW-03" "root disk used percent" "< ${DISK_WARN_PCT}%" "${disk_actual}%" "warn"
    else
      check "GW-03" "root disk used percent" "< ${DISK_WARN_PCT}%" "${disk_actual}%" "pass"
    fi
  else
    check "GW-03" "root disk used percent" "< ${DISK_WARN_PCT}%" "${disk_actual}" "fail"
  fi
else
  check "GW-03" "root disk used percent" "< ${DISK_WARN_PCT}%" "ssh_failed" "fail"
fi

mem_actual="unread"
if oaw_ssh "awk '/MemTotal/ {t=\$2} /MemAvailable/ {a=\$2} END { if (t>0) printf \"%d\", (t-a)*100/t; else print 100 }' /proc/meminfo"; then
  mem_actual="${OAW_SSH_OUT}"
  if [[ "${mem_actual}" =~ ^[0-9]+$ ]]; then
    if [[ "${mem_actual}" -ge "${MEM_WARN_PCT}" ]]; then
      check "GW-04" "memory used percent" "< ${MEM_WARN_PCT}%" "${mem_actual}%" "warn"
    else
      check "GW-04" "memory used percent" "< ${MEM_WARN_PCT}%" "${mem_actual}%" "pass"
    fi
  else
    check "GW-04" "memory used percent" "< ${MEM_WARN_PCT}%" "${mem_actual}" "fail"
  fi
else
  check "GW-04" "memory used percent" "< ${MEM_WARN_PCT}%" "ssh_failed" "fail"
fi

if [[ ! -f "${LITELLM_EXAMPLE_YAML}" ]]; then
  check "GW-05" "live catalog vs example YAML" "model_name set matches example" "example_yaml_missing" "fail"
elif live_cfg="$(oaw_live_config)"; then
  live_names="$(oaw_model_names "${live_cfg}")"
  example_names="$(oaw_model_names "${LITELLM_EXAMPLE_YAML}")"
  drift_ec=0
  drift_actual="$(
    LIVE_NAMES="${live_names}" EXAMPLE_NAMES="${example_names}" python3 - <<'PY'
import os, sys
live = set(os.environ.get("LIVE_NAMES", "").split())
example = set(os.environ.get("EXAMPLE_NAMES", "").split())
missing = sorted(example - live)
extra = sorted(live - example)
if not missing and not extra:
    print("match (%d ids)" % len(example))
    sys.exit(0)
bits = []
if missing:
    bits.append("missing=" + ",".join(missing))
if extra:
    bits.append("extra=" + ",".join(extra))
print(" ".join(bits) or "drift")
sys.exit(1)
PY
  )" || drift_ec=$?
  if [[ "${drift_ec}" -eq 0 ]]; then
    check "GW-05" "live catalog vs example YAML" "model_name set matches example" "${drift_actual}" "pass"
  else
    check "GW-05" "live catalog vs example YAML" "model_name set matches example" "${drift_actual}" "fail"
  fi
else
  check "GW-05" "live catalog vs example YAML" "model_name set matches example" "live_config_unread" "fail"
fi
