# Read-only network reachability. Sourced by oaw-health.sh.
# shellcheck shell=bash
# shellcheck disable=SC2154

section "network"

# NET-01: TCP 22 on gateway-host
if oaw_tcp "${GATEWAY_HOST}" 22 "${TCP_TIMEOUT}"; then
  check "NET-01" "gateway-host TCP 22 reachable" "tcp/${GATEWAY_HOST}:22 open" "open" "pass"
else
  check "NET-01" "gateway-host TCP 22 reachable" "tcp/${GATEWAY_HOST}:22 open" "timeout/refused" "fail"
fi

# NET-02: SSH as agent1
if oaw_ssh_ok; then
  check "NET-02" "SSH agent1@gateway-host" "ssh ok (BatchMode)" "ssh_ok" "pass"
else
  actual="${OAW_SSH_ERR:-ssh_failed}"
  if [[ -z "${actual}" ]]; then
    actual="ssh_failed"
  fi
  check "NET-02" "SSH agent1@gateway-host" "ssh ok (BatchMode)" "${actual}" "fail"
fi

# NET-03: TCP to GPU Ollama from this host (hq-host). Optional path; WARN if not routable.
if oaw_tcp "${GPU_HOST}" "${GPU_OLLAMA_PORT}" "${TCP_TIMEOUT}"; then
  check "NET-03" "GPU TCP from hq-host" "tcp/${GPU_HOST}:${GPU_OLLAMA_PORT} open" "open" "pass"
else
  check "NET-03" "GPU TCP from hq-host" "tcp/${GPU_HOST}:${GPU_OLLAMA_PORT} open" "not_routable_or_closed" "warn"
fi
