#!/usr/bin/env bash
# secret-guard.sh
# PreToolUse hook。
#
# 在 .claude/settings.json 掛到兩個 matcher：
#   - "Write|Edit|MultiEdit" — 檢查 file_path + content
#   - "Bash"                 — 檢查命令的 write target + 原始 input
#
# 目的：擋寫入敏感路徑（Write/Edit 或 shell redirection/copy），以及擋
# secret-like 內容被埋進檔案或命令。

set -uo pipefail

HOOK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$HOOK_DIR/_lib.sh"

read_input
load_override

# 路徑 pattern（ERE）。消費端可透過 config 的 SECRET_PATH_EXTRA[] 追加。
PATH_PATTERNS=(
  '(^|/)\.env(\.|$)'
  '(^|/)credentials\.json$'
  '\.pem$'
  '\.key$'
  '\.p12$'
  '\.pfx$'
  '(^|/)id_rsa$'
  '(^|/)id_ed25519$'
  '(^|/)\.ssh/'
  '(^|/)\.aws/credentials'
  '(^|/)\.kube/config'
)
if [[ ${#PB_SECRET_PATH_EXTRA[@]} -gt 0 ]]; then
  PATH_PATTERNS+=("${PB_SECRET_PATH_EXTRA[@]}")
fi

# 內容 pattern（ERE）。掃整個 HOOK_INPUT，不管 secret 是塞在哪個欄位
# （content、new_string、command 裡的 heredoc 等）都能抓到。
CONTENT_PATTERNS=(
  '-----BEGIN (RSA |EC |DSA |OPENSSH |ENCRYPTED )?PRIVATE KEY-----'
  'AKIA[0-9A-Z]{16}'
  'aws_secret_access_key[[:space:]]*=[[:space:]]*[A-Za-z0-9/+=]{20,}'
  'ghp_[A-Za-z0-9]{30,}'
  'xox[baprs]-[A-Za-z0-9-]{10,}'
  'sk-[A-Za-z0-9]{20,}'
)
if [[ ${#PB_SECRET_CONTENT_EXTRA[@]} -gt 0 ]]; then
  CONTENT_PATTERNS+=("${PB_SECRET_CONTENT_EXTRA[@]}")
fi

check_path() {
  local p="$1"
  [[ -z "$p" ]] && return 0
  local pattern
  for pattern in "${PATH_PATTERNS[@]}"; do
    if echo "$p" | grep -E -q -e "$pattern"; then
      block "secret-guard: 拒絕寫入敏感路徑：${p}（命中 /${pattern}/）"
    fi
  done
}

check_content() {
  local body="$1"
  [[ -z "$body" ]] && return 0
  local pattern
  for pattern in "${CONTENT_PATTERNS[@]}"; do
    if echo "$body" | grep -E -q -e "$pattern"; then
      block "secret-guard: 偵測到 secret-like 內容（命中 /${pattern}/）"
    fi
  done
}

# --- Bash 命令檢查 -----------------------------------------------------------

# 解析 shell 命令，逐行印出可能的 write target。
# 啟發式：處理常見形式 `> path`、`>> path`、`| tee [-a] path`，以及 cp /
# mv / install / rsync 的位置引數。不做完整 quoted string tokenize——作為
# 防禦層即可，不是 parser。
extract_write_targets() {
  local cmd="$1"
  # 正規化空白
  local flat
  flat="$(echo "$cmd" | tr '\n' ' ')"

  # Redirection：`> path`、`>> path`，> 前可有可無空白。
  # 排除 `2>` / `&>` 避免 stderr-only redirection 誤判。
  echo "$flat" | grep -oE '([^0-9&]|^)>>?[[:space:]]*[^[:space:]|&;<>()]+' \
    | sed -E 's/^.*>>?[[:space:]]*//'

  # `tee [-a] path ...`
  echo "$flat" | grep -oE '(^|[[:space:]|])tee[[:space:]]+(-a[[:space:]]+)?[^[:space:]|&;<>()]+' \
    | sed -E 's/.*tee[[:space:]]+(-a[[:space:]]+)?//'

  # `cp|mv|install|rsync ... <dest>` — 取最後一個位置引數當 dest。
  echo "$flat" \
    | grep -oE '(^|[[:space:]|;&])(cp|mv|install|rsync)([[:space:]]+-[A-Za-z]+)*([[:space:]]+[^[:space:]|&;<>()]+)+' \
    | awk '{print $NF}'

  # `dd ... of=path`
  echo "$flat" | grep -oE 'dd[[:space:]][^|&;<>()]*of=[^[:space:]|&;<>()]+' \
    | sed -E 's/.*of=//'
}

tool_name="$(get_json_string tool_name)"
file_path="$(get_json_string file_path)"
command="$(get_json_string command)"

# 內容：每次都掃 raw input。多種 tool shape 都可能夾帶 secret。
check_content "$HOOK_INPUT"

# Write/Edit 的路徑檢查
check_path "$file_path"

# Bash 的路徑檢查——檢視 redirection / copy 的 target。
if [[ "$tool_name" == "Bash" || -n "$command" ]]; then
  while IFS= read -r target; do
    [[ -z "$target" ]] && continue
    # 去掉外層 quote
    target="${target#\"}"; target="${target%\"}"
    target="${target#\'}"; target="${target%\'}"

    # 含變數展開（`$VAR`、`${VAR}`、`~`、backtick/command substitution）的
    # target 無法靜態檢查，直接擋——否則 `target=$HOME/.ssh/id_rsa;
    # tee "$target"` 就會繞過敏感路徑保護。誤判時請改用字面路徑，或人工
    # 審過再執行。
    case "$target" in
      *\$*|*\`*|'~'*)
        block "secret-guard: 拒絕含變數/tilde 展開的 write target：'${target}'（路徑無法靜態驗證）"
        ;;
    esac

    check_path "$target"
  done < <(extract_write_targets "$command")
fi

exit 0
