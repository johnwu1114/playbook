#!/usr/bin/env bash
# Playbook hooks 共用函式。
# 由各 hook source 進去，不獨立執行。

# 把 Claude Code 送進 stdin 的 JSON 收進 HOOK_INPUT（沒 stdin 就留空字串）。
read_input() {
  if [[ -t 0 ]]; then
    HOOK_INPUT=""
  else
    HOOK_INPUT="$(cat)"
  fi
}

# 從 `.claude/playbook-hooks.conf` 載入 override 設定（repo-local、團隊共用、
# commit 進 repo）。
#
# 此檔**永不** `source`——每行以 regex 解析，只接受白名單 KEY 去填 `PB_*`
# 變數。所有 value 都是**純資料**（regex pattern、布林），不會被當 shell
# 展開。後果是：branch 頂多能放寬/收緊規則，無法注入 shell code。
# 可接受的 key 清單見 guides/hooks-cookbook.md。
#
# 填入（全部加 PB_ 前綴避免呼叫端衝突）：
#   PB_SECRET_PATH_EXTRA      (陣列，來自 SECRET_PATH_EXTRA[]=<val>)
#   PB_SECRET_CONTENT_EXTRA   (陣列，來自 SECRET_CONTENT_EXTRA[]=<val>)
#   PB_DANGEROUS_EXTRA        (陣列，來自 DANGEROUS_EXTRA[]=<val>)
#   PB_MIGRATION_EXTRA        (陣列，來自 MIGRATION_EXTRA[]=<val>)
#   PB_AUTO_FORMAT_DISABLED   (純量，"1" 表示停用)
#   PB_PRECOMMIT_TEST_ENABLED (純量，"1" 表示啟用——見 pre-commit-test.sh)
load_override() {
  PB_SECRET_PATH_EXTRA=()
  PB_SECRET_CONTENT_EXTRA=()
  PB_DANGEROUS_EXTRA=()
  PB_MIGRATION_EXTRA=()
  PB_AUTO_FORMAT_DISABLED=""
  PB_PRECOMMIT_TEST_ENABLED=""

  # 預設路徑相對 CWD（假設 Claude Code 從專案 root 啟動）。測試用這個 env
  # var 改道。
  local cfg="${PLAYBOOK_HOOKS_CONFIG:-.claude/playbook-hooks.conf}"
  [[ -f "$cfg" ]] || return 0

  local line key val is_array
  while IFS= read -r line || [[ -n "$line" ]]; do
    # 不依賴外部工具 trim 前後空白。
    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    [[ -z "$line" ]] && continue
    case "$line" in \#*) continue ;; esac

    # 比對 `KEY=VAL` 或 `KEY[]=VAL`
    if [[ "$line" =~ ^([A-Z_][A-Z0-9_]*)(\[\])?=(.*)$ ]]; then
      key="${BASH_REMATCH[1]}"
      is_array="${BASH_REMATCH[2]}"
      val="${BASH_REMATCH[3]}"
    else
      continue
    fi

    if [[ -n "$is_array" ]]; then
      case "$key" in
        SECRET_PATH_EXTRA)    PB_SECRET_PATH_EXTRA+=("$val") ;;
        SECRET_CONTENT_EXTRA) PB_SECRET_CONTENT_EXTRA+=("$val") ;;
        DANGEROUS_EXTRA)      PB_DANGEROUS_EXTRA+=("$val") ;;
        MIGRATION_EXTRA)      PB_MIGRATION_EXTRA+=("$val") ;;
      esac
    else
      case "$key" in
        AUTO_FORMAT_DISABLED)    PB_AUTO_FORMAT_DISABLED="$val" ;;
        PRECOMMIT_TEST_ENABLED)  PB_PRECOMMIT_TEST_ENABLED="$val" ;;
      esac
    fi
  done < "$cfg"

  return 0
}

# 用 sed 從 HOOK_INPUT 抓頂層字串欄位。簡陋但對 `file_path`、`command`、
# `tool_name` 這類值夠可靠。巢狀路徑只比對最末層 key 名。
get_json_string() {
  local key="$1"
  echo "$HOOK_INPUT" \
    | tr '\n' ' ' \
    | grep -oE "\"${key}\"[[:space:]]*:[[:space:]]*\"([^\"\\]|\\\\.)*\"" \
    | head -1 \
    | sed -E "s/^\"${key}\"[[:space:]]*:[[:space:]]*\"(.*)\"\$/\\1/" \
    | sed 's/\\"/"/g'
}

# 印 blocking 訊息到 stderr 並 exit 2（Claude Code 會擋下 tool call 並把
# stderr 顯示出來）。
block() {
  echo "[hook-block] $*" >&2
  exit 2
}

# 非阻斷式提示到 stderr，exit code 維持 0。
advise() {
  echo "[hook-advise] $*" >&2
}
