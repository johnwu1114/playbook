#!/usr/bin/env bash
# auto-format.sh
# PostToolUse hook（matcher: Write|Edit|MultiEdit）。
# 依檔案副檔名對變更檔跑對應的 formatter。Fail-open：工具沒裝或副檔名
# 不支援就 exit 0，避免誤擋 Claude。

set -uo pipefail

HOOK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$HOOK_DIR/_lib.sh"

read_input
load_override

if [[ "${PB_AUTO_FORMAT_DISABLED:-0}" == "1" ]]; then
  exit 0
fi

file_path="$(get_json_string file_path)"
if [[ -z "$file_path" || ! -f "$file_path" ]]; then
  exit 0
fi

ext="${file_path##*.}"
ext="${ext,,}"  # 轉小寫

have() { command -v "$1" >/dev/null 2>&1; }

# 跑 formatter；非 0 exit 時發 advisory（不擋），讓使用者至少知道 hook
# 跑了但失敗。靜默失敗會掩蓋設定錯誤，「為什麼我的檔沒被格式化？」變得
# 無從 debug。
run_fmt() {
  local tool="$1"; shift
  if ! "$tool" "$@" >/dev/null 2>&1; then
    advise "auto-format: ${tool} 對 ${file_path} 以非 0 exit 結束"
  fi
}

case "$ext" in
  ts|tsx|js|jsx|mjs|cjs|json|jsonc|md|mdx|html|css|scss|less|yaml|yml|graphql)
    if { [[ -f biome.json ]] || [[ -f biome.jsonc ]]; } && have biome; then
      run_fmt biome format --write "$file_path"
    elif have prettier; then
      run_fmt prettier --write --log-level=silent "$file_path"
    fi
    ;;
  py)
    if have ruff; then
      run_fmt ruff format "$file_path"
    elif have black; then
      run_fmt black --quiet "$file_path"
    fi
    ;;
  go)
    have gofmt && run_fmt gofmt -w "$file_path"
    ;;
  rs)
    have rustfmt && run_fmt rustfmt "$file_path"
    ;;
  sh|bash)
    have shfmt && run_fmt shfmt -w "$file_path"
    ;;
  *)
    # 此副檔名無對應 formatter——no-op。
    ;;
esac

exit 0
