# Read-only helpers for tfy-health.sh. Sourced, not executed.
# shellcheck shell=bash
: "${TFY_VERBOSE:=0}"
: "${TFY_JSON:=0}"
: "${SCRIPT_DIR:?}"

tfy_init() {
  local identity="${SSH_IDENTITY/#\~/${HOME}}"
  SSH_IDENTITY="${identity}"

  if [[ -z "${LITELLM_EXAMPLE_YAML}" ]]; then
    LITELLM_EXAMPLE_YAML="${SCRIPT_DIR}/../../../hq-tools/secrets/litellm_config.commercial.example.yaml"
  fi
  if [[ -f "${LITELLM_EXAMPLE_YAML}" ]]; then
    LITELLM_EXAMPLE_YAML="$(cd "$(dirname "${LITELLM_EXAMPLE_YAML}")" && pwd)/$(basename "${LITELLM_EXAMPLE_YAML}")"
  fi

  LITELLM_BASE_URL="http://${GATEWAY_HOST}:${LITELLM_PORT}"
  GPU_BASE_URL="http://${GPU_HOST}:${GPU_OLLAMA_PORT}"
  CPU_BASE_URL="http://${CPU_OLLAMA_HOST}:${CPU_OLLAMA_PORT}"
  export LITELLM_BASE_URL GPU_BASE_URL CPU_BASE_URL
  : "${LITELLM_ENV_REMOTE}" "${LITELLM_VENV_REMOTE}" "${HQ_HOST}" "${HQ_USER}"

  TFY_TMP="$(mktemp -d /tmp/tfy-health.XXXXXX)"
  TFY_RESULTS="${TFY_TMP}/results.tsv"
  : >"${TFY_RESULTS}"
  TFY_LAST_RAW=""
  TFY_CURL_CODE="000"
  TFY_CURL_BODY=""
  TFY_HTTP_CODE="000"
  TFY_HTTP_BODY=""
  export TFY_HTTP_CODE TFY_HTTP_BODY TFY_CURL_CODE TFY_CURL_BODY TFY_VERBOSE TFY_JSON
  TFY_SSH_OUT=""
  TFY_SSH_ERR=""
  TFY_GATEWAY_SSH_STATE=""

  PASS_COUNT=0
  FAIL_COUNT=0
  WARN_COUNT=0
  MODULE_ORDER=()
  CURRENT_MODULE=""

  if [[ -t 1 ]]; then
    C_PASS=$'\033[32m'
    C_FAIL=$'\033[31m'
    C_WARN=$'\033[33m'
    C_BOLD=$'\033[1m'
    C_RESET=$'\033[0m'
  else
    C_PASS=""
    C_FAIL=""
    C_WARN=""
    C_BOLD=""
    C_RESET=""
  fi

  trap 'rm -rf "${TFY_TMP}"' EXIT
}

tfy_header() {
  local stamp
  stamp="$(date -u +%Y%m%dT%H%M%SZ)"
  TFY_STAMP="${stamp}"
  printf '%stfy-health%s  supporting-infra  %s\n' "${C_BOLD}" "${C_RESET}" "${stamp}"
  printf 'targets  gateway=%s user=%s  gpu=%s:%s  bao=%s\n' \
    "${GATEWAY_HOST}" "${GATEWAY_USER}" "${GPU_HOST}" "${GPU_OLLAMA_PORT}" "${OPENBAO_ADDR}"
  printf 'mode     read-only (no restarts, no remote writes, no model pulls)\n'
}

tfy_sanitize() {
  python3 -c '
import re, sys
s = sys.stdin.read()
s = s.replace("\r", " ").replace("\t", " ")
s = s.replace("\n", " ")
if "BEGIN " in s and "PRIVATE" in s:
    s = "<redacted>"
s = re.sub(
    r"(?i)(api[-_]?key|secret|token|password|bearer|authorization)([\"=: ]+)(\S+)",
    r"\1\2<redacted>",
    s,
)
s = " ".join(s.split())
if len(s) > 400:
    s = s[:400] + "..."
sys.stdout.write(s)
' <<<"${1-}"
}

tfy_truncate() {
  local s="${1-}"
  s="${s//$'\n'/ }"
  s="${s//$'\t'/ }"
  if ((${#s} > 120)); then
    printf '%s...' "${s:0:120}"
  else
    printf '%s' "${s}"
  fi
}

section() {
  CURRENT_MODULE="$1"
  local seen=0
  local m
  for m in "${MODULE_ORDER[@]+"${MODULE_ORDER[@]}"}"; do
    if [[ "${m}" == "${CURRENT_MODULE}" ]]; then
      seen=1
      break
    fi
  done
  if [[ "${seen}" -eq 0 ]]; then
    MODULE_ORDER+=("${CURRENT_MODULE}")
  fi
  printf '\n%s== %s ==%s\n' "${C_BOLD}" "${CURRENT_MODULE}" "${C_RESET}"
}

check() {
  local id="$1"
  local description="$2"
  local expected="$3"
  local actual="$4"
  local status="$5"
  local color=""
  local label=""

  case "${status}" in
    pass)
      color="${C_PASS}"
      label="PASS"
      PASS_COUNT=$((PASS_COUNT + 1))
      ;;
    warn)
      color="${C_WARN}"
      label="WARN"
      WARN_COUNT=$((WARN_COUNT + 1))
      ;;
    *)
      status="fail"
      color="${C_FAIL}"
      label="FAIL"
      FAIL_COUNT=$((FAIL_COUNT + 1))
      ;;
  esac

  printf ' %s%s%s  %-6s  %-36s  expect: %s   got: %s\n' \
    "${color}" "${label}" "${C_RESET}" \
    "${id}" "${description}" \
    "$(tfy_truncate "${expected}")" \
    "$(tfy_truncate "${actual}")"

  if [[ "${TFY_VERBOSE}" -eq 1 && "${status}" == "fail" && -n "${TFY_LAST_RAW}" ]]; then
    printf '       raw: %s\n' "$(tfy_sanitize "${TFY_LAST_RAW}")"
  fi

  printf '%s\t%s\t%s\t%s\t%s\t%s\n' \
    "${id}" \
    "$(tfy_sanitize "${description}")" \
    "$(tfy_sanitize "${expected}")" \
    "$(tfy_sanitize "${actual}")" \
    "${status}" \
    "${CURRENT_MODULE}" >>"${TFY_RESULTS}"

  TFY_LAST_RAW=""
}

tfy_tcp() {
  local host="$1"
  local port="$2"
  local t="${3:-${TCP_TIMEOUT}}"
  local err="${TFY_TMP}/tcp.err"
  local ec=0
  python3 - "${host}" "${port}" "${t}" 2>"${err}" <<'PY'
import socket, sys
host, port, timeout = sys.argv[1], int(sys.argv[2]), float(sys.argv[3])
sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
sock.settimeout(timeout)
try:
    sock.connect((host, port))
except Exception as exc:
    sys.stderr.write(type(exc).__name__)
    sys.exit(1)
finally:
    sock.close()
PY
  ec=$?
  if [[ "${ec}" -ne 0 ]]; then
    TFY_LAST_RAW="$(cat "${err}" 2>/dev/null || true)"
    return 1
  fi
  return 0
}

tfy_curl() {
  local url="$1"
  shift
  local body="${TFY_TMP}/curl.body"
  local err="${TFY_TMP}/curl.err"
  local code
  : >"${body}"
  : >"${err}"
  code="$(
    curl -sS -o "${body}" -w '%{http_code}' \
      --connect-timeout "${CURL_CONNECT_TIMEOUT}" \
      --max-time "${CURL_MAX_TIME}" \
      "$@" \
      "${url}" 2>"${err}" || true
  )"
  if [[ -z "${code}" ]]; then
    code="000"
  fi
  TFY_CURL_CODE="${code}"
  TFY_CURL_BODY="$(cat "${body}" 2>/dev/null || true)"
  local errtxt
  errtxt="$(cat "${err}" 2>/dev/null || true)"
  if [[ "${code}" == "000" && -n "${errtxt}" ]]; then
    TFY_LAST_RAW="${errtxt}"
  else
    TFY_LAST_RAW="${TFY_CURL_BODY}"
  fi
}

tfy_curl_max() {
  local saved="${CURL_MAX_TIME}"
  CURL_MAX_TIME="$1"
  shift
  tfy_curl "$@"
  CURL_MAX_TIME="${saved}"
}

tfy_ssh() {
  local cmd_timeout="${TFY_SSH_TIMEOUT:-${SSH_CMD_TIMEOUT}}"
  TFY_SSH_OUT=""
  TFY_SSH_ERR=""

  if [[ "${TFY_GATEWAY_SSH_STATE}" == "down" ]]; then
    TFY_SSH_ERR="ssh_skipped: gateway unreachable"
    TFY_LAST_RAW="${TFY_SSH_ERR}"
    return 1
  fi

  if [[ ! -r "${SSH_IDENTITY}" ]]; then
    TFY_GATEWAY_SSH_STATE="down"
    TFY_SSH_ERR="identity missing: ${SSH_IDENTITY}"
    TFY_LAST_RAW="${TFY_SSH_ERR}"
    return 1
  fi

  local out="${TFY_TMP}/ssh.out"
  local err="${TFY_TMP}/ssh.err"
  : >"${out}"
  : >"${err}"
  local ec=0
  timeout --signal=KILL "${cmd_timeout}" \
    ssh -n \
      -o BatchMode=yes \
      -o ConnectTimeout="${SSH_CONNECT_TIMEOUT}" \
      -o ConnectionAttempts=1 \
      -o IdentitiesOnly=yes \
      -o PreferredAuthentications=publickey \
      -o StrictHostKeyChecking=accept-new \
      -o LogLevel=ERROR \
      -i "${SSH_IDENTITY}" \
      "${GATEWAY_USER}@${GATEWAY_HOST}" \
      "$@" >"${out}" 2>"${err}" || ec=$?

  TFY_SSH_OUT="$(cat "${out}" 2>/dev/null || true)"
  TFY_SSH_ERR="$(cat "${err}" 2>/dev/null || true)"
  TFY_LAST_RAW="${TFY_SSH_OUT}"
  if [[ -n "${TFY_SSH_ERR}" ]]; then
    TFY_LAST_RAW="${TFY_SSH_OUT} ${TFY_SSH_ERR}"
  fi

  if [[ "${ec}" -eq 0 ]]; then
    TFY_GATEWAY_SSH_STATE="up"
    return 0
  fi
  if [[ "${ec}" -eq 124 || "${ec}" -eq 137 || "${ec}" -eq 255 ]]; then
    TFY_GATEWAY_SSH_STATE="down"
  fi
  return "${ec}"
}

tfy_split_http() {
  local blob="$1"
  TFY_HTTP_BODY="${blob%__HTTP__*}"
  if [[ "${blob}" == *"__HTTP__"* ]]; then
    TFY_HTTP_CODE="${blob##*__HTTP__}"
    TFY_HTTP_CODE="${TFY_HTTP_CODE//$'\n'/}"
  else
    TFY_HTTP_CODE="000"
  fi
}

tfy_ssh_curl() {
  local url="$1"
  local max_t="${2:-${CURL_MAX_TIME}}"
  local extra="${3-}"
  local cmd_t=$((max_t + SSH_CONNECT_TIMEOUT + 5))
  TFY_HTTP_BODY=""
  TFY_HTTP_CODE="000"
  if TFY_SSH_TIMEOUT="${cmd_t}" tfy_ssh "curl -sS --connect-timeout ${CURL_CONNECT_TIMEOUT} --max-time ${max_t} -w __HTTP__%{http_code} ${extra} ${url}"; then
    tfy_split_http "${TFY_SSH_OUT}"
    return 0
  fi
  tfy_split_http "${TFY_SSH_OUT}"
  return 1
}

tfy_ssh_ok() {
  if [[ "${TFY_GATEWAY_SSH_STATE}" == "up" ]]; then
    return 0
  fi
  if [[ "${TFY_GATEWAY_SSH_STATE}" == "down" ]]; then
    return 1
  fi
  if tfy_ssh "printf ssh_ok"; then
    if [[ "${TFY_SSH_OUT}" == "ssh_ok" ]]; then
      return 0
    fi
  fi
  return 1
}

tfy_live_config() {
  local dest="${TFY_TMP}/live_litellm_config.yaml"
  if [[ -s "${dest}" ]]; then
    printf '%s' "${dest}"
    return 0
  fi
  if tfy_ssh "cat -- ${LITELLM_CONFIG_REMOTE}"; then
    printf '%s\n' "${TFY_SSH_OUT}" >"${dest}"
    printf '%s' "${dest}"
    return 0
  fi
  return 1
}

tfy_model_names() {
  python3 - "$1" <<'PY'
import re, sys
path = sys.argv[1]
names = []
seen = set()
try:
    text = open(path, encoding="utf-8", errors="replace").read()
except OSError:
    sys.exit(1)
for line in text.splitlines():
    m = re.match(r"^\s*-\s*model_name:\s*['\"]?([^'\"#\s]+)", line)
    if m:
        name = m.group(1)
        if name not in seen:
            seen.add(name)
            names.append(name)
print("\n".join(names))
PY
}

tfy_blob() {
  local dest="${TFY_TMP}/${1}"
  printf '%s' "${2}" >"${dest}"
  printf '%s' "${dest}"
}

tfy_has_model() {
  local json="$1"
  local want="$2"
  local blob
  blob="$(tfy_blob has_model.json "${json}")"
  python3 - "${want}" "${blob}" <<'PY'
import json, sys
want, path = sys.argv[1], sys.argv[2]
try:
    data = json.loads(open(path, encoding="utf-8", errors="replace").read())
except Exception:
    sys.exit(1)
found = []
for item in data.get("models") or []:
    if not isinstance(item, dict):
        continue
    for key in ("name", "model"):
        val = item.get(key) or ""
        if val:
            found.append(str(val))
ok = any(name == want or name.startswith(want + ":") for name in found)
sys.exit(0 if ok else 1)
PY
}

tfy_generate_text() {
  local json="$1"
  local blob
  blob="$(tfy_blob generate.json "${json}")"
  python3 - "${blob}" <<'PY'
import json, sys
path = sys.argv[1]
raw = open(path, encoding="utf-8", errors="replace").read()
try:
    data = json.loads(raw)
except Exception:
    print("")
    sys.exit(1)
if isinstance(data, dict) and data.get("error"):
    err = data["error"]
    if isinstance(err, dict):
        print(str(err.get("message") or err)[:120])
    else:
        print(str(err)[:120])
    sys.exit(2)
text = ""
if isinstance(data, dict):
    text = str(data.get("response") or "")
print(text)
PY
}

tfy_vram_status() {
  local json="$1"
  local want="$2"
  local blob
  blob="$(tfy_blob vram.json "${json}")"
  python3 - "${want}" "${GPU_VRAM_RATIO}" "${blob}" <<'PY'
import json, sys
want, ratio_need, path = sys.argv[1], float(sys.argv[2]), sys.argv[3]
try:
    data = json.loads(open(path, encoding="utf-8", errors="replace").read())
except Exception:
    print("unreadable_ps")
    sys.exit(1)
match = None
for item in data.get("models") or []:
    if not isinstance(item, dict):
        continue
    name = str(item.get("name") or item.get("model") or "")
    if name == want or name.startswith(want + ":"):
        match = item
        break
if match is None:
    print("not_loaded")
    sys.exit(2)
size = float(match.get("size") or 0)
vram = float(match.get("size_vram") or 0)
if size <= 0:
    print("size=0")
    sys.exit(1)
ratio = vram / size
print(f"size_vram={int(vram)} size={int(size)} ratio={ratio:.2f}")
if ratio >= ratio_need:
    sys.exit(0)
if vram <= 0:
    sys.exit(3)
sys.exit(4)
PY
}

tfy_chat_ok() {
  local json="$1"
  local blob
  blob="$(tfy_blob chat.json "${json}")"
  python3 - "${blob}" <<'PY'
import json, sys
path = sys.argv[1]
raw = open(path, encoding="utf-8", errors="replace").read()
try:
    data = json.loads(raw)
except Exception:
    print("unreadable_json")
    sys.exit(1)
if not isinstance(data, dict):
    print("not_object")
    sys.exit(1)
if data.get("error"):
    err = data["error"]
    if isinstance(err, dict):
        msg = str(err.get("message") or err)
    else:
        msg = str(err)
    print("error:" + msg.replace("\n", " ")[:120])
    sys.exit(2)
parts = []
for ch in data.get("choices") or []:
    if not isinstance(ch, dict):
        continue
    msg = ch.get("message") or {}
    if isinstance(msg, dict) and msg.get("content"):
        parts.append(str(msg["content"]))
    delta = ch.get("delta") or {}
    if isinstance(delta, dict) and delta.get("content"):
        parts.append(str(delta["content"]))
text = " ".join("".join(parts).split())
if "ok" in text.lower():
    print(text[:80] or "ok")
    sys.exit(0)
print((text[:80] if text else "empty_content"))
sys.exit(3)
PY
}

tfy_bao_health() {
  local blob
  blob="$(tfy_blob bao.json "${TFY_CURL_BODY}")"
  python3 - "${TFY_CURL_CODE}" "${blob}" <<'PY'
import json, sys
code, path = sys.argv[1], sys.argv[2]
raw = open(path, encoding="utf-8", errors="replace").read()
sealed = None
data = None
try:
    data = json.loads(raw)
    if isinstance(data, dict) and "sealed" in data:
        sealed = data.get("sealed")
except Exception:
    data = None
if code == "200" and sealed is False:
    print("HTTP 200 sealed=false")
    sys.exit(0)
if sealed is True:
    print(f"HTTP {code} sealed=true")
    sys.exit(2)
if data is None:
    print(f"HTTP {code} unreadable")
    sys.exit(1)
print(f"HTTP {code} sealed={sealed}")
sys.exit(1)
PY
}

tfy_write_json() {
  local dest="$1"
  python3 - "${TFY_RESULTS}" "${dest}" "${TFY_STAMP}" "${PASS_COUNT}" "${FAIL_COUNT}" "${WARN_COUNT}" <<'PY'
import json, sys
src, dest, stamp, p, f, w = sys.argv[1:7]
checks = []
modules = {}
with open(src, encoding="utf-8") as fh:
    for line in fh:
        parts = line.rstrip("\n").split("\t")
        if len(parts) < 6:
            continue
        cid, desc, expected, actual, status, module = parts[:6]
        rec = {
            "id": cid,
            "description": desc,
            "expected": expected,
            "actual": actual,
            "status": status,
            "module": module,
        }
        checks.append(rec)
        slot = modules.setdefault(module, {"pass": 0, "fail": 0, "warn": 0})
        if status in slot:
            slot[status] += 1
fail_n, warn_n, pass_n = int(f), int(w), int(p)
if fail_n:
    verdict = "FAIL"
elif warn_n:
    verdict = "WARN"
else:
    verdict = "PASS"
doc = {
    "timestamp": stamp,
    "suite": "supporting-infra",
    "verdict": verdict,
    "counts": {"pass": pass_n, "fail": fail_n, "warn": warn_n},
    "modules": modules,
    "checks": checks,
}
with open(dest, "w", encoding="utf-8") as out:
    json.dump(doc, out, indent=2)
    out.write("\n")
print(dest)
PY
}

tfy_summary() {
  local verdict="PASS"
  local color="${C_PASS}"
  if [[ "${FAIL_COUNT}" -gt 0 ]]; then
    verdict="FAIL"
    color="${C_FAIL}"
  elif [[ "${WARN_COUNT}" -gt 0 ]]; then
    verdict="WARN"
    color="${C_WARN}"
  fi

  printf '\n%s== summary ==%s\n' "${C_BOLD}" "${C_RESET}"
  python3 - "${TFY_RESULTS}" <<'PY'
import sys
from collections import OrderedDict
path = sys.argv[1]
order = OrderedDict()
with open(path, encoding="utf-8") as fh:
    for line in fh:
        parts = line.rstrip("\n").split("\t")
        if len(parts) < 6:
            continue
        status, module = parts[4], parts[5]
        slot = order.setdefault(module, {"pass": 0, "fail": 0, "warn": 0})
        if status in slot:
            slot[status] += 1
for module, slot in order.items():
    print(f" {module:12}  PASS={slot['pass']:<3} FAIL={slot['fail']:<3} WARN={slot['warn']}")
PY

  printf ' OVERALL      %s%s%s  pass=%s fail=%s warn=%s\n' \
    "${color}" "${verdict}" "${C_RESET}" \
    "${PASS_COUNT}" "${FAIL_COUNT}" "${WARN_COUNT}"

  if [[ "${TFY_JSON}" -eq 1 ]]; then
    local runs_dir
    mkdir -p "${SCRIPT_DIR}/../runs"
    runs_dir="$(cd "${SCRIPT_DIR}/../runs" && pwd)"
    local dest="${runs_dir}/${TFY_STAMP}.json"
    local written
    written="$(tfy_write_json "${dest}")"
    printf ' json         %s\n' "${written}"
  fi

  if [[ "${FAIL_COUNT}" -gt 0 ]]; then
    return 1
  fi
  if [[ "${WARN_COUNT}" -gt 0 ]]; then
    return 2
  fi
  return 0
}
