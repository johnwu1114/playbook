#!/usr/bin/env bash
# pre-commit-test.sh
# PreToolUse hook（matcher: Bash）。只在命令是 `git commit` 時觸發。
#
# Opt-in：除非 `.claude/playbook-hooks.conf` 有 `PRECOMMIT_TEST_ENABLED=1`
# 否則靜默。啟用後 auto-detect 專案類型跑對應測試命令，測試失敗就擋下
# commit。
#
# 安全性：測試命令寫死在本 script（不從 config 讀），惡意 branch 頂多
# 能翻開關 flag，無法注入 shell。若 auto-detect 不符合你的專案佈局，
# fork 或提 PR 改 detect_cmd。

set -uo pipefail

HOOK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$HOOK_DIR/_lib.sh"

read_input
load_override

if [[ "${PB_PRECOMMIT_TEST_ENABLED:-0}" != "1" ]]; then
  exit 0
fi

command="$(get_json_string command)"
if [[ -z "$command" ]]; then
  exit 0
fi

# 只在真正的 `git commit` 時觸發。
if ! echo "$command" | grep -Eq '(^|[^[:alnum:]_./-])git[[:space:]]+commit([[:space:]]|$)'; then
  exit 0
fi

# --amend 略過（開發者在迭代上一個 commit，不是交付新邏輯）。
if echo "$command" | grep -Eq '(^|[[:space:]])--amend([[:space:]]|$)'; then
  exit 0
fi

# 從專案佈局 auto-detect 測試命令。順序：package.json → pyproject/pytest
# → go → csproj。命令寫死，RCE surface 為 0。
detect_cmd() {
  if [[ -f package.json ]] && grep -q '"test"[[:space:]]*:' package.json; then
    # `--silent` 壓掉 npm 自己的 banner。
    echo 'npm test --silent'
    return
  fi
  if [[ -f pyproject.toml ]] && grep -Eq '\[tool\.pytest\.ini_options\]|pytest' pyproject.toml; then
    echo 'pytest -x --no-header -q'
    return
  fi
  if [[ -f pytest.ini ]]; then
    echo 'pytest -x --no-header -q'
    return
  fi
  if [[ -f go.mod ]]; then
    echo 'go test -count=1 ./...'
    return
  fi
  # nullglob 避免沒 match 時 `*.csproj` 當字面字串。
  shopt -s nullglob
  local csprojs=( *.csproj )
  shopt -u nullglob
  if [[ ${#csprojs[@]} -gt 0 ]]; then
    echo 'dotnet test --nologo -v quiet'
    return
  fi
  echo ''
}

detected="$(detect_cmd)"
if [[ -z "$detected" ]]; then
  # 不認得的專案佈局——靜默略過，不擋下 git commit。
  advise "pre-commit-test: 無法辨識此專案的測試命令，略過"
  exit 0
fi

echo "[pre-commit-test] running: $detected" >&2
if ! bash -c "$detected" >&2; then
  block "pre-commit-test: '${detected}' 失敗。請修好測試，或在 .claude/playbook-hooks.conf 設 PRECOMMIT_TEST_ENABLED=0 停用本 hook"
fi

exit 0
