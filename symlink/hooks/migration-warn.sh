#!/usr/bin/env bash
# migration-warn.sh
# PreToolUse hook（matcher: Write|Edit|MultiEdit）。
# Claude 觸碰到 migration 檔時印提醒（**不擋**）。對齊
# policies/architecture-defaults.md：DB 先於 app、非阻塞 DDL、rollback
# 策略、向後相容。

set -uo pipefail

HOOK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$HOOK_DIR/_lib.sh"

read_input
load_override

MIGRATION_PATTERNS=(
  '(^|/)migrations?/'
  '(^|/)db/migrate/'
  '(^|/)alembic/versions/'
  '(^|/)prisma/migrations/'
  '(^|/)liquibase/'
  '(^|/)flyway/sql/'
  '\.migration\.sql$'
)

if [[ ${#PB_MIGRATION_EXTRA[@]} -gt 0 ]]; then
  MIGRATION_PATTERNS+=("${PB_MIGRATION_EXTRA[@]}")
fi

file_path="$(get_json_string file_path)"
if [[ -z "$file_path" ]]; then
  exit 0
fi

for pattern in "${MIGRATION_PATTERNS[@]}"; do
  if echo "$file_path" | grep -E -q -e "$pattern"; then
    cat >&2 <<EOF
[hook-advise] 偵測到 migration 檔變更：$file_path
  出車前確認：
    1. Rollback 計畫（down migration 或文件化的反向步驟）
    2. DB 先於 app 部署（見 policies/architecture-defaults.md）
    3. 大表用非阻塞 DDL（CREATE INDEX CONCURRENTLY，避免長時間 rewrite）
    4. Rollout 期間向後相容——舊版 app 必須仍能跑在新 schema 上
EOF
    exit 0
  fi
done

exit 0
