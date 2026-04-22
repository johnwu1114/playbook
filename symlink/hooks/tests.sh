#!/usr/bin/env bash
# Playbook hooks 的回歸測試。
# 從 playbook repo root 執行：bash symlink/hooks/tests.sh
#
# 涵蓋 Codex adversarial review 找出的 bypass：
#   - secret-guard 必須涵蓋 Bash 的 write target（cp/mv/>/tee）
#   - override 絕不可 auto-source repo-controlled shell
#   - dangerous-bash 必須抓到 rm -fr / rm -r -f / git push --force-with-lease
#
# 每個測試驗 hook 的 exit code。Exit 0 = 全過，exit 1 = 至少一個失敗。

set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLAYBOOK_ROOT="$(cd "$HERE/../.." && pwd)"

# 所有測試跑在 scratch dir，避免汙染呼叫者的環境。
WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT
cd "$WORKDIR"
# Override config 現在是 repo-local（`.claude/playbook-hooks.conf`），直接
# 在 scratch dir 建立專案佈局即可，不用再沙盒 $HOME。
mkdir -p .claude
unset PLAYBOOK_HOOKS_CONFIG

pass=0
fail=0
failures=()

# run_hook <hook-name> <json-input>
# 跑一次 hook，stderr 收進 $LAST_STDERR，exit code 由 stdout 印出。
# 之前跑兩次會讓 suite 時間翻倍、且可能掩蓋「一次過一次沒過」的 flaky
# 或順序 bug。
run_hook() {
  local hook="$1" input="$2" rc stderr_file
  stderr_file="$(mktemp)"
  echo "$input" | bash "$PLAYBOOK_ROOT/symlink/hooks/$hook" >/dev/null 2>"$stderr_file"
  rc=$?
  LAST_STDERR="$(cat "$stderr_file")"
  rm -f "$stderr_file"
  echo "$rc"
}

# assert_exit <label> <expected-rc> <hook> <json>
assert_exit() {
  local label="$1" want="$2" hook="$3" json="$4" got
  got="$(run_hook "$hook" "$json")"
  if [[ "$got" == "$want" ]]; then
    pass=$((pass + 1))
    printf '  \033[32mPASS\033[0m  %s\n' "$label"
  else
    fail=$((fail + 1))
    failures+=("$label (want=$want got=$got)")
    printf '  \033[31mFAIL\033[0m  %s  (want=%s got=%s)\n' "$label" "$want" "$got"
    [[ -n "${LAST_STDERR:-}" ]] && printf '        stderr: %s\n' "$LAST_STDERR"
  fi
}

section() { printf '\n\033[1m%s\033[0m\n' "$*"; }

# ---------------------------------------------------------------------------
section '1) dangerous-bash — rm 變體'

assert_exit 'rm -rf /'          2 dangerous-bash.sh '{"tool_input":{"command":"rm -rf /"}}'
assert_exit 'rm -fr /'          2 dangerous-bash.sh '{"tool_input":{"command":"rm -fr /"}}'
assert_exit 'rm -r -f /'        2 dangerous-bash.sh '{"tool_input":{"command":"rm -r -f /"}}'
assert_exit 'rm -f -r /'        2 dangerous-bash.sh '{"tool_input":{"command":"rm -f -r /"}}'
assert_exit 'rm --recursive --force /' \
                                2 dangerous-bash.sh '{"tool_input":{"command":"rm --recursive --force /"}}'
assert_exit 'rm -rf ~'          2 dangerous-bash.sh '{"tool_input":{"command":"rm -rf ~"}}'
assert_exit 'rm -rf ~/foo'      2 dangerous-bash.sh '{"tool_input":{"command":"rm -rf ~/foo"}}'
assert_exit 'rm -rf build (safe)' \
                                0 dangerous-bash.sh '{"tool_input":{"command":"rm -rf build"}}'
assert_exit 'rm -r without -f (safe)' \
                                0 dangerous-bash.sh '{"tool_input":{"command":"rm -r node_modules"}}'

section '2) dangerous-bash — git push 變體'

assert_exit 'git push --force'  2 dangerous-bash.sh '{"tool_input":{"command":"git push --force origin main"}}'
assert_exit 'git push -f'       2 dangerous-bash.sh '{"tool_input":{"command":"git push -f origin feature"}}'
assert_exit 'git push --force-with-lease' \
                                2 dangerous-bash.sh '{"tool_input":{"command":"git push --force-with-lease origin main"}}'
assert_exit 'git push --force-with-lease=main' \
                                2 dangerous-bash.sh '{"tool_input":{"command":"git push --force-with-lease=main origin"}}'
assert_exit 'git push (safe)'   0 dangerous-bash.sh '{"tool_input":{"command":"git push origin main"}}'

section '3) dangerous-bash — regex 層'

assert_exit '--no-verify'       2 dangerous-bash.sh '{"tool_input":{"command":"git commit --no-verify -m x"}}'
assert_exit 'DROP TABLE'        2 dangerous-bash.sh '{"tool_input":{"command":"psql -c \"DROP TABLE users\""}}'
assert_exit 'TRUNCATE TABLE'    2 dangerous-bash.sh '{"tool_input":{"command":"mysql -e \"TRUNCATE TABLE orders\""}}'
assert_exit 'chmod -R 777'      2 dangerous-bash.sh '{"tool_input":{"command":"chmod -R 777 /var/www"}}'
assert_exit 'ls (safe)'         0 dangerous-bash.sh '{"tool_input":{"command":"ls -la"}}'

# ---------------------------------------------------------------------------
section '4) secret-guard — Write/Edit 路徑'

assert_exit '.env path'         2 secret-guard.sh '{"tool_name":"Write","tool_input":{"file_path":"config/.env","content":"FOO=bar"}}'
assert_exit '*.pem path'        2 secret-guard.sh '{"tool_name":"Edit","tool_input":{"file_path":"certs/server.pem","content":"x"}}'
assert_exit 'README (safe)'     0 secret-guard.sh '{"tool_name":"Write","tool_input":{"file_path":"README.md","content":"hello"}}'

section '5) secret-guard — Bash redirection（Finding #1）'

assert_exit 'cat > .env'        2 secret-guard.sh '{"tool_name":"Bash","tool_input":{"command":"cat > .env"}}'
assert_exit 'printf > config/.env' \
                                2 secret-guard.sh '{"tool_name":"Bash","tool_input":{"command":"printf x > config/.env"}}'
assert_exit 'tee credentials.json' \
                                2 secret-guard.sh '{"tool_name":"Bash","tool_input":{"command":"echo foo | tee credentials.json"}}'
assert_exit 'cp to .env'        2 secret-guard.sh '{"tool_name":"Bash","tool_input":{"command":"cp /tmp/src config/.env"}}'
assert_exit 'mv to id_rsa'      2 secret-guard.sh '{"tool_name":"Bash","tool_input":{"command":"mv /tmp/k ~/.ssh/id_rsa"}}'
assert_exit 'echo > safe.txt'   0 secret-guard.sh '{"tool_name":"Bash","tool_input":{"command":"echo hi > safe.txt"}}'

section '6) secret-guard — content pattern'

assert_exit 'private key in content' \
                                2 secret-guard.sh '{"tool_name":"Write","tool_input":{"file_path":"safe.txt","content":"-----BEGIN RSA PRIVATE KEY-----\nabc"}}'
assert_exit 'AWS access key id' 2 secret-guard.sh '{"tool_name":"Write","tool_input":{"file_path":"safe.txt","content":"key AKIAIOSFODNN7EXAMPLE"}}'

# ---------------------------------------------------------------------------
section '7) Override 機制 — repo-local 純資料 config'

# Safety regression：若 load_override 曾經 regress 到會 `source` repo 內
# 的 shell 檔，這個測試會抓到。放一個有副作用的檔、跑 hook、驗證副作用
# 沒發動。
cat > .claude/hooks-config.sh <<'POISON'
echo '[POISONED]' > "$WORKDIR/poisoned-marker"
POISON
run_hook dangerous-bash.sh '{"tool_input":{"command":"ls"}}' >/dev/null
if [[ -e "$WORKDIR/poisoned-marker" ]]; then
  fail=$((fail + 1))
  failures+=('SECURITY: repo 內的 hooks-config.sh 被 source 了')
  printf '  \033[31mFAIL\033[0m  repo 內的 shell 檔被 source\n'
else
  pass=$((pass + 1))
  printf '  \033[32mPASS\033[0m  repo 內的 shell 檔絕不被 source\n'
fi
rm -f .claude/hooks-config.sh

# 純資料 key 的 pattern 擴充。
cat > .claude/playbook-hooks.conf <<'EOF'
DANGEROUS_EXTRA[]=terraform[[:space:]]+destroy
SECRET_PATH_EXTRA[]=^custom/secrets/
MIGRATION_EXTRA[]=^schema/migrate/
EOF
assert_exit 'DANGEROUS_EXTRA 加入 terraform destroy' \
                                2 dangerous-bash.sh '{"tool_input":{"command":"terraform destroy -auto-approve"}}'
assert_exit 'SECRET_PATH_EXTRA 加入 custom/secrets' \
                                2 secret-guard.sh '{"tool_name":"Write","tool_input":{"file_path":"custom/secrets/key","content":"x"}}'

# 純資料 parser 絕不展開 unknown key 的值（避免 command substitution）。
rm -f "$WORKDIR/unknown-ran"
cat > .claude/playbook-hooks.conf <<'EOF'
UNKNOWN_KEY=$(touch unknown-ran)
EOF
run_hook dangerous-bash.sh '{"tool_input":{"command":"ls"}}' >/dev/null
if [[ -e "$WORKDIR/unknown-ran" ]]; then
  fail=$((fail + 1))
  failures+=('SECURITY: unknown key 在 conf 裡觸發了 command substitution')
  printf '  \033[31mFAIL\033[0m  unknown-key 的值觸發了 command substitution\n'
else
  pass=$((pass + 1))
  printf '  \033[32mPASS\033[0m  parser 不展開 unknown-key 值\n'
fi

# 已退役的 PRECOMMIT_TEST_COMMAND 必須被忽略——拿掉這 key 就是為了消除
# pre-commit-test.sh 的 RCE 路徑。
rm -f "$WORKDIR/rce-marker"
cat > .claude/playbook-hooks.conf <<'EOF'
PRECOMMIT_TEST_COMMAND=touch "$WORKDIR/rce-marker"
PRECOMMIT_TEST_ENABLED=1
EOF
# 不建 package.json 的 "test" script，讓 detect_cmd 回傳空字串 →
# pre-commit-test 靜默退出。測試重點：退役的 key 絕不能復活被執行。
assert_exit '退役的 PRECOMMIT_TEST_COMMAND 不動作' \
                                0 pre-commit-test.sh '{"tool_input":{"command":"git commit -m x"}}'
if [[ -e "$WORKDIR/rce-marker" ]]; then
  fail=$((fail + 1))
  failures+=('SECURITY: 退役的 PRECOMMIT_TEST_COMMAND 被執行了')
  printf '  \033[31mFAIL\033[0m  退役的 key PRECOMMIT_TEST_COMMAND 被執行\n'
else
  pass=$((pass + 1))
  printf '  \033[32mPASS\033[0m  退役的 PRECOMMIT_TEST_COMMAND 被忽略（無 RCE）\n'
fi
rm -f .claude/playbook-hooks.conf

# ---------------------------------------------------------------------------
section '8) dangerous-bash — compound operator（BSD tr regression）'

# sed/tr delimiter 必須是 \001（八進位），不能用 \x01（GNU-only hex）。
# 之前的 bug：BSD tr 把 \x01 當字面，split_segments 靜默 no-op，
# `echo x && rm -rf /` 的後半直接放行。
assert_exit 'echo x && rm -rf /'  2 dangerous-bash.sh '{"tool_input":{"command":"echo x && rm -rf /"}}'
assert_exit 'echo x || rm -rf /'  2 dangerous-bash.sh '{"tool_input":{"command":"echo x || rm -rf /"}}'
assert_exit 'echo x ; rm -rf /'   2 dangerous-bash.sh '{"tool_input":{"command":"echo x ; rm -rf /"}}'
assert_exit 'echo x | rm -rf /'   2 dangerous-bash.sh '{"tool_input":{"command":"echo x | rm -rf /"}}'

section '9) dangerous-bash — wrapper 繞過'

assert_exit 'command git push -f' 2 dangerous-bash.sh '{"tool_input":{"command":"command git push -f origin main"}}'
assert_exit '/usr/bin/git push -f' \
                                  2 dangerous-bash.sh '{"tool_input":{"command":"/usr/bin/git push -f origin main"}}'
assert_exit 'FOO=1 git push -f'   2 dangerous-bash.sh '{"tool_input":{"command":"FOO=1 git push -f origin main"}}'
assert_exit "bash -c 'rm -rf /'"  2 dangerous-bash.sh '{"tool_input":{"command":"bash -c '\''rm -rf /'\''"}}'
assert_exit 'bash -c "rm -rf /"'  2 dangerous-bash.sh '{"tool_input":{"command":"bash -c \"rm -rf /\""}}'
assert_exit "sh -c 'git push --force'" \
                                  2 dangerous-bash.sh '{"tool_input":{"command":"sh -c '\''git push --force origin main'\''"}}'
assert_exit 'bash -c "ls" (safe)' 0 dangerous-bash.sh '{"tool_input":{"command":"bash -c \"ls\""}}'

section '10) secret-guard — 含變數展開的 write target'

# 之前的 bug：extract_write_targets 只看字面字串，所以
# `target=.../id_rsa; tee "$target"` 這種變數間接繞過了路徑檢查。
assert_exit 'tee "$VAR"'          2 secret-guard.sh '{"tool_name":"Bash","tool_input":{"command":"target=/tmp/x; tee \"$target\""}}'
assert_exit '> "$VAR"'            2 secret-guard.sh '{"tool_name":"Bash","tool_input":{"command":"p=.env; echo hi > \"$p\""}}'
assert_exit 'cp ... ${DEST}'      2 secret-guard.sh '{"tool_name":"Bash","tool_input":{"command":"cp src ${DEST}"}}'
assert_exit 'tee ~/.ssh/foo'      2 secret-guard.sh '{"tool_name":"Bash","tool_input":{"command":"tee ~/.ssh/foo"}}'

section '11) pre-commit-test — auto-detect + 無 RCE 的 opt-in'

rm -f .claude/playbook-hooks.conf

# 預設停用（沒 config 檔）。
assert_exit '停用（無 conf）：no-op' \
                                0 pre-commit-test.sh '{"tool_input":{"command":"git commit -m x"}}'

# 啟用但找不到專案佈局 → 靜默略過（不擋）。
cat > .claude/playbook-hooks.conf <<'EOF'
PRECOMMIT_TEST_ENABLED=1
EOF
assert_exit '啟用 + 無佈局：no-op' \
                                0 pre-commit-test.sh '{"tool_input":{"command":"git commit -m x"}}'

# 啟用 + package.json 有通過的 `test` script → exit 0。
cat > package.json <<'EOF'
{ "name": "t", "scripts": { "test": "true" } }
EOF
assert_exit '啟用 + npm test 通過' \
                                0 pre-commit-test.sh '{"tool_input":{"command":"git commit -m x"}}'
# 改 scripts.test 為失敗命令 → 必須擋下。
cat > package.json <<'EOF'
{ "name": "t", "scripts": { "test": "false" } }
EOF
assert_exit '啟用 + npm test 失敗 → 擋下' \
                                2 pre-commit-test.sh '{"tool_input":{"command":"git commit -m x"}}'
# --amend 必須略過，即使測試會失敗。
assert_exit '啟用 + --amend：no-op' \
                                0 pre-commit-test.sh '{"tool_input":{"command":"git commit --amend"}}'
rm -f package.json

# 非 `git commit` 的 Bash 命令不該觸發。
cat > package.json <<'EOF'
{ "name": "t", "scripts": { "test": "false" } }
EOF
assert_exit '啟用 + ls：no-op' \
                                0 pre-commit-test.sh '{"tool_input":{"command":"ls"}}'
rm -f package.json
rm -f .claude/playbook-hooks.conf

# ---------------------------------------------------------------------------
section '12) migration-warn'

assert_exit 'migration 檔提醒（不擋）' \
                                0 migration-warn.sh '{"tool_input":{"file_path":"db/migrations/001_users.sql"}}'
assert_exit '非 migration no-op' \
                                0 migration-warn.sh '{"tool_input":{"file_path":"src/server.ts"}}'

# ---------------------------------------------------------------------------
section '結果'
printf '\n  通過：%d\n  失敗：%d\n' "$pass" "$fail"
if [[ $fail -gt 0 ]]; then
  printf '\n失敗項目：\n'
  for f in "${failures[@]}"; do
    printf '  - %s\n' "$f"
  done
  exit 1
fi
exit 0
