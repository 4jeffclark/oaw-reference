# Read-only CPU Ollama on oc-model-01 loopback. No pulls.
# shellcheck shell=bash
# shellcheck disable=SC2154

section "ollama-cpu"

cpu_tags=""
if tfy_ssh_curl "${CPU_BASE_URL}/api/tags"; then
  cpu_tags="${TFY_HTTP_BODY}"
fi
if [[ "${TFY_HTTP_CODE}" == "200" ]]; then
  check "CPU-01" "CPU Ollama API on loopback" "HTTP 200 /api/tags" "HTTP ${TFY_HTTP_CODE}" "pass"
else
  check "CPU-01" "CPU Ollama API on loopback" "HTTP 200 /api/tags" "HTTP ${TFY_HTTP_CODE:-000}" "fail"
fi

if [[ -n "${cpu_tags}" ]] && tfy_has_model "${cpu_tags}" "${CPU_MODEL}"; then
  check "CPU-02" "CPU model present" "${CPU_MODEL} in /api/tags" "present" "pass"
else
  actual="absent"
  if [[ -z "${cpu_tags}" ]]; then
    actual="tags_unread"
  fi
  check "CPU-02" "CPU model present" "${CPU_MODEL} in /api/tags" "${actual}" "fail"
fi
