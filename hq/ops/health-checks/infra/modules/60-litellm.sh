# Read-only LiteLLM gateway checks. No restarts, no env dumps, no secret prints.
# shellcheck shell=bash
# shellcheck disable=SC2154

section "litellm"

oaw_curl "${LITELLM_BASE_URL}/health/liveliness"
live_body="${OAW_CURL_BODY,,}"
if [[ "${OAW_CURL_CODE}" == "200" && "${live_body}" == *alive* ]]; then
  check "LLM-01" "liveliness" "HTTP 200 body contains alive" "HTTP ${OAW_CURL_CODE} alive" "pass"
else
  check "LLM-01" "liveliness" "HTTP 200 body contains alive" "HTTP ${OAW_CURL_CODE}" "fail"
fi

oaw_curl "${LITELLM_BASE_URL}/health/readiness"
if [[ "${OAW_CURL_CODE}" == "200" ]]; then
  check "LLM-02" "readiness" "HTTP 200" "HTTP ${OAW_CURL_CODE}" "pass"
else
  check "LLM-02" "readiness" "HTTP 200" "HTTP ${OAW_CURL_CODE}" "fail"
fi

if live_cfg="$(oaw_live_config)"; then
  if grep -E -q '^[[:space:]]*health_check_ignore_transient_errors[[:space:]]*:' "${live_cfg}"; then
    check "LLM-03" "ignore-transient flag absent" "health_check_ignore_transient_errors not set" "present_in_live_yaml" "fail"
  else
    check "LLM-03" "ignore-transient flag absent" "health_check_ignore_transient_errors not set" "absent" "pass"
  fi
else
  check "LLM-03" "ignore-transient flag absent" "health_check_ignore_transient_errors not set" "live_config_unread" "fail"
fi

if oaw_ssh "if test -f ${CHATGPT_AUTH_REMOTE}; then printf present; else printf missing; fi"; then
  if [[ "${OAW_SSH_OUT}" == "present" ]]; then
    check "LLM-04" "ChatGPT auth.json present" "file exists (not read)" "present" "pass"
  else
    check "LLM-04" "ChatGPT auth.json present" "file exists (not read)" "missing" "warn"
  fi
else
  check "LLM-04" "ChatGPT auth.json present" "file exists (not read)" "unread" "warn"
fi

if oaw_ssh "journalctl -u ${LITELLM_SERVICE} --since '${JOURNAL_SINCE}' -p err -n 50 --no-pager -q"; then
  journal_out="${OAW_SSH_OUT}"
  journal_count=0
  while IFS= read -r journal_line; do
    if [[ -n "${journal_line}" ]]; then
      journal_count=$((journal_count + 1))
    fi
  done <<<"${journal_out}"
  if [[ "${journal_count}" -ge "${JOURNAL_ERROR_WARN}" ]]; then
    check "LLM-05" "recent litellm journal errors" "0 error-priority lines since '${JOURNAL_SINCE}'" "${journal_count} lines" "warn"
  else
    check "LLM-05" "recent litellm journal errors" "0 error-priority lines since '${JOURNAL_SINCE}'" "0 lines" "pass"
  fi
else
  check "LLM-05" "recent litellm journal errors" "0 error-priority lines since '${JOURNAL_SINCE}'" "journal_unread" "warn"
fi

oaw_virtual_ok() {
  local model="$1"
  local id="$2"
  local payload="${OAW_TMP}/chat-${id}.json"
  python3 - "${payload}" "${model}" <<'PY'
import json, sys
path, model = sys.argv[1], sys.argv[2]
doc = {
    "model": model,
    "messages": [{"role": "user", "content": "Reply with exactly: ok"}],
    "max_tokens": 32,
    "stream": False,
}
with open(path, "w", encoding="utf-8") as fh:
    json.dump(doc, fh)
PY
  oaw_curl_max "${CHAT_TIMEOUT}" "${LITELLM_BASE_URL}/v1/chat/completions" \
    -H "Content-Type: application/json" \
    --data-binary "@${payload}"
  if [[ "${OAW_CURL_CODE}" != "200" ]]; then
    check "${id}" "${model} answers ok" "HTTP 200 content contains ok" "HTTP ${OAW_CURL_CODE}" "fail"
    return 0
  fi
  chat_ec=0
  chat_text="$(oaw_chat_ok "${OAW_CURL_BODY}")" || chat_ec=$?
  if [[ "${chat_ec}" -eq 0 ]]; then
    check "${id}" "${model} answers ok" "HTTP 200 content contains ok" "ok" "pass"
  else
    check "${id}" "${model} answers ok" "HTTP 200 content contains ok" "${chat_text:-no_ok}" "fail"
  fi
}

oaw_virtual_ok "${LITELLM_VIRTUAL_COMMISSION}" "LLM-06"
oaw_virtual_ok "${LITELLM_VIRTUAL_SMOKE}" "LLM-07"
