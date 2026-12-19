# Read-only OpenBao checks on hq-host loopback. Never reads KV / secrets.
# shellcheck shell=bash
# shellcheck disable=SC2154

section "openbao"

bao_unit="$(systemctl is-active "${OPENBAO_SERVICE}" 2>/dev/null || true)"
if [[ "${bao_unit}" == "active" ]]; then
  check "BAO-01" "openbao.service active" "active" "${bao_unit}" "pass"
else
  if [[ -z "${bao_unit}" ]]; then
    bao_unit="unavailable"
  fi
  check "BAO-01" "openbao.service active" "active" "${bao_unit}" "fail"
fi

# Unauthenticated seal/health only. -k: sandbox self-signed listener cert.
oaw_curl "${OPENBAO_ADDR}/v1/sys/health" -k
bao_actual=""
bao_ec=0
bao_actual="$(oaw_bao_health)" || bao_ec=$?
if [[ "${bao_ec}" -eq 0 ]]; then
  check "BAO-02" "sys/health unsealed" "HTTP 200 sealed=false" "${bao_actual}" "pass"
else
  if [[ -z "${bao_actual}" ]]; then
    bao_actual="HTTP ${OAW_CURL_CODE}"
  fi
  check "BAO-02" "sys/health unsealed" "HTTP 200 sealed=false" "${bao_actual}" "fail"
fi
