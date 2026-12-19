# Read-only GPU Ollama on the Windows peer. No pulls, no SSH to Windows.
# Probe HTTP via gateway-host (required) and from hq-host (report; WARN if not routable).
# shellcheck shell=bash
# shellcheck disable=SC2154

section "ollama-gpu"

gpu_tags=""

# GPU-01: HTTP /api/tags from the gateway host (stdout only; no remote writes).
if oaw_ssh_curl "${GPU_BASE_URL}/api/tags"; then
  gpu_tags="${OAW_HTTP_BODY}"
fi
if [[ "${OAW_HTTP_CODE}" == "200" ]]; then
  check "GPU-01" "API reachable from gateway" "HTTP 200 /api/tags" "HTTP ${OAW_HTTP_CODE}" "pass"
else
  check "GPU-01" "API reachable from gateway" "HTTP 200 /api/tags" "HTTP ${OAW_HTTP_CODE:-000}" "fail"
fi

# GPU-02: HTTP /api/tags from this host (hq-host), if the 192.0.2.133 route exists.
oaw_curl "${GPU_BASE_URL}/api/tags"
if [[ "${OAW_CURL_CODE}" == "200" ]]; then
  check "GPU-02" "API reachable from hq-host" "HTTP 200 /api/tags" "HTTP ${OAW_CURL_CODE}" "pass"
else
  check "GPU-02" "API reachable from hq-host" "HTTP 200 /api/tags" "HTTP ${OAW_CURL_CODE} (not routable?)" "warn"
fi

if [[ -n "${gpu_tags}" ]] && oaw_has_model "${gpu_tags}" "${GPU_MODEL_REQUIRED}"; then
  check "GPU-03" "required GPU model present" "${GPU_MODEL_REQUIRED} in /api/tags" "present" "pass"
else
  actual="absent"
  if [[ -z "${gpu_tags}" ]]; then
    actual="tags_unread"
  fi
  check "GPU-03" "required GPU model present" "${GPU_MODEL_REQUIRED} in /api/tags" "${actual}" "fail"
fi

# GPU-04: timed generate. Read-only inference; does not pull.
gen_body=""
gen_extra="-H 'Content-Type: application/json' -d '{\"model\":\"${GPU_MODEL_REQUIRED}\",\"prompt\":\"Reply with exactly: ok\",\"stream\":false}'"
if oaw_ssh_curl "${GPU_BASE_URL}/api/generate" "${GENERATE_TIMEOUT}" "${gen_extra}"; then
  gen_body="${OAW_HTTP_BODY}"
fi
if [[ "${OAW_HTTP_CODE}" == "200" && -n "${gen_body}" ]]; then
  gen_ec=0
  gen_text="$(oaw_generate_text "${gen_body}")" || gen_ec=$?
  if [[ "${gen_ec}" -eq 0 && "${gen_text,,}" == *ok* ]]; then
    check "GPU-04" "generate replies ok in 30s" "response contains ok" "ok" "pass"
  else
    check "GPU-04" "generate replies ok in 30s" "response contains ok" "${gen_text:-no_ok}" "fail"
  fi
else
  check "GPU-04" "generate replies ok in 30s" "response contains ok within ${GENERATE_TIMEOUT}s" "HTTP ${OAW_HTTP_CODE:-000}" "fail"
fi

# GPU-05: resident model should be on VRAM, not CPU-offloaded.
ps_body=""
if oaw_ssh_curl "${GPU_BASE_URL}/api/ps"; then
  ps_body="${OAW_HTTP_BODY}"
fi
if [[ "${OAW_HTTP_CODE}" == "200" && -n "${ps_body}" ]]; then
  vram_ec=0
  vram_actual="$(oaw_vram_status "${ps_body}" "${GPU_MODEL_REQUIRED}")" || vram_ec=$?
  case "${vram_ec}" in
    0) check "GPU-05" "qwen size_vram approx size" "size_vram/size >= ${GPU_VRAM_RATIO}" "${vram_actual}" "pass" ;;
    4) check "GPU-05" "qwen size_vram approx size" "size_vram/size >= ${GPU_VRAM_RATIO}" "${vram_actual}" "warn" ;;
    *) check "GPU-05" "qwen size_vram approx size" "size_vram/size >= ${GPU_VRAM_RATIO}" "${vram_actual:-unreadable}" "fail" ;;
  esac
else
  check "GPU-05" "qwen size_vram approx size" "size_vram/size >= ${GPU_VRAM_RATIO}" "ps_unread" "fail"
fi

# GPU-06: optional gemma. WARN if missing.
if [[ -n "${gpu_tags}" ]] && oaw_has_model "${gpu_tags}" "${GPU_MODEL_OPTIONAL}"; then
  check "GPU-06" "optional GPU model present" "${GPU_MODEL_OPTIONAL} in /api/tags" "present" "pass"
else
  actual="absent"
  if [[ -z "${gpu_tags}" ]]; then
    actual="tags_unread"
  fi
  check "GPU-06" "optional GPU model present" "${GPU_MODEL_OPTIONAL} in /api/tags" "${actual}" "warn"
fi
