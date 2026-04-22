#!/usr/bin/env bash
# dangerous-bash.sh
# PreToolUse hook（matcher: Bash）。
#
# 兩種方式擋下 shell 命令：
#   (a) 結構化檢查：對 rm、git push 這類常見破壞性動作做 tokenize 後判定，
#       能處理 regex 抓不到的 flag 順序變體；
#   (b) Regex 黑名單：對不需結構就能辨識的命令（DROP TABLE、chmod -R 777、
#       fork bomb 等）直接 regex 比對。
#
# 這是啟發式的第一道防線，**不是沙盒**——真正的邊界仍是 approval mode +
# code review。

set -uo pipefail

HOOK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$HOOK_DIR/_lib.sh"

read_input
load_override

# Regex 黑名單（ERE、不分大小寫）。消費端用 DANGEROUS_EXTRA[] 追加。
REGEX_PATTERNS=(
  '(^|[[:space:]])--no-verify([[:space:]]|$)'
  '(^|[[:space:]])--no-gpg-sign([[:space:]]|$)'
  'DROP[[:space:]]+TABLE'
  'DROP[[:space:]]+DATABASE'
  'TRUNCATE[[:space:]]+TABLE'
  'chmod[[:space:]]+-R[[:space:]]+777'
  'mkfs\.'
  ':\(\)[[:space:]]*\{'
)
if [[ ${#PB_DANGEROUS_EXTRA[@]} -gt 0 ]]; then
  REGEX_PATTERNS+=("${PB_DANGEROUS_EXTRA[@]}")
fi

# 在 recursive/force 移除中視為危險的目標。
DANGEROUS_RM_TARGETS=(
  '/'      # root
  '~'      # home
  '~/'     # home
  '.'      # cwd
  './'     # cwd
  '..'     # parent
  '../'    # parent
  '*'      # glob
  '$HOME'  # 字面 $HOME
)

# 把命令切成 pipeline segment 以便分別檢查。
# 保守切法：只在頂層 `|`、`;`、`&&`、`||`、`&` 切——不完整處理 quoted
# 字串，作為啟發式層可以接受。
#
# delimiter 用八進位 `\001`（SOH），GNU 與 BSD 的 sed/tr 都相容。`\x01`
# 只有 GNU tr 認得；BSD tr 會當字面 `\x01` 處理，導致切分靜默失效
# （`echo x && rm -rf /` 整段被當一個 segment，放行）。
split_segments() {
  local cmd="$1"
  # 把 compound operator 換成單一 delimiter 再切。
  # $'\001' 會插入字面 SOH，讓輸出在 GNU/BSD sed + GNU/BSD tr 都通。之前
  # 用 `\x01` 只 GNU 認得；BSD 把它當字面字串，切分靜默 no-op，
  # `echo x && rm -rf /` 就沒被結構化檢查抓到。
  echo "$cmd" \
    | sed -E $'s/(\\|\\||&&|;|[|&])/\001/g' \
    | tr $'\001' '\n'
}

# 把單一 segment tokenize 成 word，結果放全域 TOKENS 陣列。
# 會 strip 開頭的 env-var 賦值與常見 wrapper 前綴，讓 `/usr/bin/git push
# -f`、`command git push -f`、`FOO=1 git push -f` 都 tokenize 成
# `git push -f`，結構化檢查才抓得到。
tokenize_segment() {
  local seg="$1"
  # shellcheck disable=SC2206
  local -a raw=( $seg )
  local i=0
  # 1) 跳過開頭的 `ENV_VAR=value` 賦值。
  while [[ $i -lt ${#raw[@]} ]]; do
    case "${raw[$i]}" in
      [A-Z_]*=*) i=$((i+1)) ;;
      *) break ;;
    esac
  done
  # 2) 跳過單一 wrapper keyword（只是轉交給真正的命令）。
  #    `exec` / `eval` 也順便吃掉——它們出現頻率低，且 regex 層（看原始
  #    命令）通常能抓到濫用。
  case "${raw[$i]:-}" in
    command|exec|builtin) i=$((i+1)) ;;
  esac
  # 3) 若命令以絕對/相對路徑給（如 `/usr/bin/git`、`./bin/rm`），取 basename，
  #    讓結構化檢查仍能命中。
  local head="${raw[$i]:-}"
  case "$head" in
    */*) raw[$i]="${head##*/}" ;;
  esac
  TOKENS=( "${raw[@]:$i}" )
}

# 若原始 segment 長得像 `(bash|sh|zsh) -c <payload>`，把 payload 重新
# tokenize 後跑結構化檢查。對 quoted payload 像 `bash -c 'rm -rf /'` 做
# word-splitting 會弄丟結構，所以得直接從 segment 原文用 regex 抓 payload。
# 命中時把 TOKENS 設為 payload 的 tokens 並回傳 0。
recurse_shell_c() {
  local seg="$1"
  [[ "$seg" =~ ^[[:space:]]*(bash|sh|zsh)[[:space:]]+-c[[:space:]]+(.*)$ ]] || return 1
  local payload="${BASH_REMATCH[2]}"
  # 去掉外層一層 quote。
  payload="${payload#\"}"; payload="${payload%\"}"
  payload="${payload#\'}"; payload="${payload%\'}"
  tokenize_segment "$payload"
  return 0
}

# TOKENS 描述一個危險 `rm` 時回傳 0。
is_dangerous_rm() {
  [[ "${TOKENS[0]:-}" == "rm" ]] || return 1
  local has_r=0 has_f=0 t target=""
  local i
  for (( i=1; i<${#TOKENS[@]}; i++ )); do
    t="${TOKENS[$i]}"
    case "$t" in
      --recursive) has_r=1 ;;
      --force)     has_f=1 ;;
      --) ;;  # flags 結束
      -*)
        # 檢查 flag cluster；含任何 r/R/f/F 都算命中。
        [[ "$t" == *[rR]* ]] && has_r=1
        [[ "$t" == *[fF]* ]] && has_f=1
        ;;
      *)
        # 第一個位置引數 = target
        [[ -z "$target" ]] && target="$t"
        ;;
    esac
  done
  if [[ $has_r -eq 1 && $has_f -eq 1 ]]; then
    local dt
    for dt in "${DANGEROUS_RM_TARGETS[@]}"; do
      [[ "$target" == "$dt" ]] && return 0
    done
    # `/*`、`~/*`、`$HOME/*` 也視為危險。
    case "$target" in
      /*[^/]*) ;;  # 任意絕對路徑（不只是 '/'）——放行
      /)       return 0 ;;
    esac
    case "$target" in
      '~/'*|'$HOME/'*) return 0 ;;
    esac
  fi
  return 1
}

# TOKENS 描述 `git push --force` / `-f` / `--force-with-lease` 時回傳 0。
is_dangerous_git_push() {
  [[ "${TOKENS[0]:-}" == "git" ]] || return 1
  [[ "${TOKENS[1]:-}" == "push" ]] || return 1
  local i t
  for (( i=2; i<${#TOKENS[@]}; i++ )); do
    t="${TOKENS[$i]}"
    case "$t" in
      -f|--force|--force-with-lease|--force-with-lease=*|--force-if-includes)
        return 0 ;;
    esac
  done
  return 1
}

command="$(get_json_string command)"
if [[ -z "$command" ]]; then
  exit 0
fi

# Regex 層（對整個命令字串比對）
for pattern in "${REGEX_PATTERNS[@]}"; do
  if echo "$command" | grep -E -q -i -e "$pattern"; then
    block "dangerous-bash: 拒絕命令（命中 /${pattern}/）"
  fi
done

# 每個 pipeline segment 的結構化檢查
while IFS= read -r seg; do
  seg="${seg#"${seg%%[![:space:]]*}"}"  # ltrim
  seg="${seg%"${seg##*[![:space:]]}"}"  # rtrim
  [[ -z "$seg" ]] && continue

  # tokenize 前先從 segment 原文拆一層 `bash -c <payload>`，讓
  # `bash -c 'rm -rf /'` 被評估為 payload 而非 bash 呼叫。
  if ! recurse_shell_c "$seg"; then
    tokenize_segment "$seg"
  fi
  [[ ${#TOKENS[@]} -eq 0 ]] && continue

  if is_dangerous_rm; then
    block "dangerous-bash: 拒絕 'rm' 同時 -r+-f 指向 '${TOKENS[*]}'"
  fi
  if is_dangerous_git_push; then
    block "dangerous-bash: 拒絕 force-push 變體 '${TOKENS[*]}'"
  fi
done < <(split_segments "$command")

exit 0
