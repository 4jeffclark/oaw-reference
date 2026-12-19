#!/usr/bin/env bash
# Read-only Open Agent Workbench sandbox supporting-infra health check.
# Run on hq-host as agent1. Never restarts services, never writes on remote
# hosts, never pulls models, never prints secret values.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./hosts.env
source "${SCRIPT_DIR}/hosts.env"
# shellcheck source=./lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

OAW_VERBOSE=0
OAW_JSON=0

usage() {
  cat <<'EOF'
Usage: oaw-health.sh [options] [module ...]

Read-only supporting-infrastructure health check for the Open Agent Workbench sandbox.
Run on hq-host as agent1 from a repo checkout (git pull, then run in place).

No module arguments runs every module. Named modules run only those checks.
This suite does not touch field runtimes (no OpenClaw, Hermes, agent-host-*, runtime-*).

Modules:
  network       NET-  reachability, SSH to gateway-host, TCP to GPU :11434
  openbao       BAO-  openbao.service + loopback https :8200 seal status
  gateway       GW-   litellm/ollama units, disk/mem WARN, catalog drift
  ollama-cpu    CPU-  loopback Ollama on gateway-host + llama3.2:3b
  ollama-gpu    GPU-  Windows Ollama 192.0.2.133 (gateway + hq-host HTTP)
  litellm       LLM-  liveliness/readiness, HA flag, virtuals oaw/*

Aliases: net bao gw cpu gpu llm, or 10 20 30 40 50 60.

Options:
  -h, --help     Show this help
  -v, --verbose  Print sanitized raw probe output under FAIL lines
  --json         Write hq/ops/health-checks/runs/<UTC timestamp>.json

Exit codes:
  0  all PASS (no FAIL, no WARN)
  1  any FAIL
  2  WARN only (no FAIL)

IPs and model names live in hosts.env; inventory CSV is the address authority.
EOF
}

oaw_resolve_module() {
  local name="$1"
  name="${name#modules/}"
  name="${name%.sh}"
  case "${name}" in
    network|net|10|10-network) printf '%s' "10-network" ;;
    openbao|bao|20|20-openbao) printf '%s' "20-openbao" ;;
    gateway|gateway-host|gw|30|30-gateway-host) printf '%s' "30-gateway-host" ;;
    ollama-cpu|cpu|40|40-ollama-cpu) printf '%s' "40-ollama-cpu" ;;
    ollama-gpu|gpu|50|50-ollama-gpu) printf '%s' "50-ollama-gpu" ;;
    litellm|llm|60|60-litellm) printf '%s' "60-litellm" ;;
    *) return 1 ;;
  esac
}

SELECTED=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    -v|--verbose)
      OAW_VERBOSE=1
      export OAW_VERBOSE
      shift
      ;;
    --json)
      OAW_JSON=1
      export OAW_JSON
      shift
      ;;
    --)
      shift
      break
      ;;
    -*)
      printf 'unknown option: %s\n' "$1" >&2
      usage >&2
      exit 1
      ;;
    *)
      SELECTED+=("$1")
      shift
      ;;
  esac
done
while [[ $# -gt 0 ]]; do
  SELECTED+=("$1")
  shift
done

MODULES=()
if [[ ${#SELECTED[@]} -eq 0 ]]; then
  MODULES=(10-network 20-openbao 30-gateway-host 40-ollama-cpu 50-ollama-gpu 60-litellm)
else
  for raw in "${SELECTED[@]}"; do
    resolved=""
    if resolved="$(oaw_resolve_module "${raw}")"; then
      dup=0
      for existing in "${MODULES[@]+"${MODULES[@]}"}"; do
        if [[ "${existing}" == "${resolved}" ]]; then
          dup=1
          break
        fi
      done
      if [[ "${dup}" -eq 0 ]]; then
        MODULES+=("${resolved}")
      fi
    else
      printf 'unknown module: %s\n' "${raw}" >&2
      usage >&2
      exit 1
    fi
  done
fi

if ! command -v python3 >/dev/null 2>&1; then
  printf 'python3 is required\n' >&2
  exit 1
fi
if ! command -v curl >/dev/null 2>&1; then
  printf 'curl is required\n' >&2
  exit 1
fi
if ! command -v timeout >/dev/null 2>&1; then
  printf 'timeout (coreutils) is required\n' >&2
  exit 1
fi

oaw_init
oaw_header

for mod in "${MODULES[@]}"; do
  mod_path="${SCRIPT_DIR}/modules/${mod}.sh"
  if [[ ! -f "${mod_path}" ]]; then
    printf 'missing module file: %s\n' "${mod_path}" >&2
    exit 1
  fi
  # shellcheck disable=SC1090
  source "${mod_path}"
done

oaw_summary
_oaw_ec=$?
exit "${_oaw_ec}"
