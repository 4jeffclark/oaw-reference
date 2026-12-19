# Read-only helpers for oaw-health.sh. Sourced, not executed.
# shellcheck shell=bash
: "${OAW_VERBOSE:=0}"
: "${OAW_JSON:=0}"
: "${SCRIPT_DIR:?}"

oaw_init() {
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

  OAW_TMP="$(mktemp -d /tmp/oaw-health.XXXXXX)"
  OAW_RESULTS="${OAW_TMP}/results.tsv"
  : >"${OAW_RESULTS}"
  OAW_LAST_RAW=""
  OAW_CURL_CODE="000"
  OAW_CURL_BODY=""
  OAW_HTTP_CODE="000"
  OAW_HTTP_BODY=""
  export OAW_HTTP_CODE OAW_HTTP_BODY OAW_CURL_CODE OAW_CURL_BODY OAW_VERBOSE OAW_JSON
  OAW_SSH_OUT=""
  OAW_SSH_ERR=""
  OAW_GATEWAY_SSH_STATE=""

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

  trap 'rm -rf "${OAW_TMP}"' EXIT
}

oaw_header() {
  local stamp
  stamp="$(date -u +%Y%m%dT%H%M%SZ)"
  OAW_STAMP="${stamp}"
  printf '%soaw-health%s  supporting-infra  %s\n' "${C_BOLD}" "${C_RESET}" "${stamp}"
  printf 'targets  gateway=%s user=%s  gpu=%s:%s  bao=%s\n' \
    "${GATEWAY_HOST}" "${GATEWAY_USER}" "${GPU_HOST}" "${GPU_OLLAMA_PORT}" "${OPENBAO_ADDR}"
  printf 'mode     read-only (no restarts, no remote writes, no model pulls)\n'
}

oaw_sanitize() {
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

oaw_truncate() {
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
    "$(oaw_truncate "${expected}")" \
    "$(oaw_truncate "${actual}")"

  if [[ "${OAW_VERBOSE}" -eq 1 && "${status}" == "fail" && -n "${OAW_LAST_RAW}" ]]; then
    printf '       raw: %s\n' "$(oaw_sanitize "${OAW_LAST_RAW}")"
  fi

  printf '%s\t%s\t%s\t%s\t%s\t%s\n' \
    "${id}" \
    "$(oaw_sanitize "${description}")" \
    "$(oaw_sanitize "${expected}")" \
    "$(oaw_sanitize "${actual}")" \
    "${status}" \
    "${CURRENT_MODULE}" >>"${OAW_RESULTS}"

  OAW_LAST_RAW=""
}

oaw_tcp() {
  local host="$1"
  local port="$2"
  local t="${3:-${TCP_TIMEOUT}}"
  local err="${OAW_TMP}/tcp.err"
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
    OAW_LAST_RAW="$(cat "${err}" 2>/dev/null || true)"
    return 1
  fi
  return 0
}

oaw_curl() {
  local url="$1"
  shift
  local body="${OAW_TMP}/curl.body"
  local err="${OAW_TMP}/curl.err"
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
  OAW_CURL_CODE="${code}"
  OAW_CURL_BODY="$(cat "${body}" 2>/dev/null || true)"
  local errtxt
  errtxt="$(cat "${err}" 2>/dev/null || true)"
  if [[ "${code}" == "000" && -n "${errtxt}" ]]; then
    OAW_LAST_RAW="${errtxt}"
  else
    OAW_LAST_RAW="${OAW_CURL_BODY}"
  fi
}

oaw_curl_max() {
  local saved="${CURL_MAX_TIME}"
  CURL_MAX_TIME="$1"
  shift
  oaw_curl "$@"
  CURL_MAX_TIME="${saved}"
}

oaw_ssh() {
  local cmd_timeout="${OAW_SSH_TIMEOUT:-${SSH_CMD_TIMEOUT}}"
  OAW_SSH_OUT=""
  OAW_SSH_ERR=""

  if [[ "${OAW_GATEWAY_SSH_STATE}" == "down" ]]; then
    OAW_SSH_ERR="ssh_skipped: gateway unreachable"
    OAW_LAST_RAW="${OAW_SSH_ERR}"
    return 1
  fi

  if [[ ! -r "${SSH_IDENTITY}" ]]; then
    OAW_GATEWAY_SSH_STATE="down"
    OAW_SSH_ERR="identity missing: ${SSH_IDENTITY}"
    OAW_LAST_RAW="${OAW_SSH_ERR}"
    return 1
  fi

  local out="${OAW_TMP}/ssh.out"
  local err="${OAW_TMP}/ssh.err"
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

  OAW_SSH_OUT="$(cat "${out}" 2>/dev/null || true)"
  OAW_SSH_ERR="$(cat "${err}" 2>/dev/null || true)"
  OAW_LAST_RAW="${OAW_SSH_OUT}"
  if [[ -n "${OAW_SSH_ERR}" ]]; then
    OAW_LAST_RAW="${OAW_SSH_OUT} ${OAW_SSH_ERR}"
  fi

  if [[ "${ec}" -eq 0 ]]; then
    OAW_GATEWAY_SSH_STATE="up"
    return 0
  fi
  if [[ "${ec}" -eq 124 || "${ec}" -eq 137 || "${ec}" -eq 255 ]]; then
    OAW_GATEWAY_SSH_STATE="down"
  fi
  return "${ec}"
}

oaw_split_http() {
  local blob="$1"
  OAW_HTTP_BODY="${blob%__HTTP__*}"
  if [[ "${blob}" == *"__HTTP__"* ]]; then
    OAW_HTTP_CODE="${blob##*__HTTP__}"
    OAW_HTTP_CODE="${OAW_HTTP_CODE//$'\n'/}"
  else
    OAW_HTTP_CODE="000"
  fi
}

oaw_ssh_curl() {
  local url="$1"
  local max_t="${2:-${CURL_MAX_TIME}}"
  local extra="${3-}"
  local cmd_t=$((max_t + SSH_CONNECT_TIMEOUT + 5))
  OAW_HTTP_BODY=""
  OAW_HTTP_CODE="000"
  if OAW_SSH_TIMEOUT="${cmd_t}" oaw_ssh "curl -sS --connect-timeout ${CURL_CONNECT_TIMEOUT} --max-time ${max_t} -w __HTTP__%{http_code} ${extra} ${url}"; then
    oaw_split_http "${OAW_SSH_OUT}"
    return 0
  fi
  oaw_split_http "${OAW_SSH_OUT}"
  return 1
}

oaw_ssh_ok() {
  if [[ "${OAW_GATEWAY_SSH_STATE}" == "up" ]]; then
    return 0
  fi
  if [[ "${OAW_GATEWAY_SSH_STATE}" == "down" ]]; then
    return 1
  fi
  if oaw_ssh "printf ssh_ok"; then
    if [[ "${OAW_SSH_OUT}" == "ssh_ok" ]]; then
      return 0
    fi
  fi
  return 1
}

oaw_live_config() {
  local dest="${OAW_TMP}/live_litellm_config.yaml"
  if [[ -s "${dest}" ]]; then
    printf '%s' "${dest}"
    return 0
  fi
  if oaw_ssh "cat -- ${LITELLM_CONFIG_REMOTE}"; then
    printf '%s\n' "${OAW_SSH_OUT}" >"${dest}"
    printf '%s' "${dest}"
    return 0
  fi
  return 1
}

oaw_model_names() {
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

oaw_blob() {
  local dest="${OAW_TMP}/${1}"
  printf '%s' "${2}" >"${dest}"
  printf '%s' "${dest}"
}

oaw_has_model() {
  local json="$1"
  local want="$2"
  local blob
  blob="$(oaw_blob has_model.json "${json}")"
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

oaw_generate_text() {
  local json="$1"
  local blob
  blob="$(oaw_blob generate.json "${json}")"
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

oaw_vram_status() {
  local json="$1"
  local want="$2"
  local blob
  blob="$(oaw_blob vram.json "${json}")"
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

oaw_chat_ok() {
  local json="$1"
  local blob
  blob="$(oaw_blob chat.json "${json}")"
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

oaw_bao_health() {
  local blob
  blob="$(oaw_blob bao.json "${OAW_CURL_BODY}")"
  python3 - "${OAW_CURL_CODE}" "${blob}" <<'PY'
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

oaw_write_json() {
  local dest="$1"
  python3 - "${OAW_RESULTS}" "${dest}" "${OAW_STAMP}" "${PASS_COUNT}" "${FAIL_COUNT}" "${WARN_COUNT}" <<'PY'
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

oaw_summary() {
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
  python3 - "${OAW_RESULTS}" <<'PY'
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

  if [[ "${OAW_JSON}" -eq 1 ]]; then
    local runs_dir
    mkdir -p "${SCRIPT_DIR}/../runs"
    runs_dir="$(cd "${SCRIPT_DIR}/../runs" && pwd)"
    local dest="${runs_dir}/${OAW_STAMP}.json"
    local written
    written="$(oaw_write_json "${dest}")"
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
