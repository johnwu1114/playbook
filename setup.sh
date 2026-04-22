#!/usr/bin/env bash

set -e

readonly ESC="$(printf '\033')"
readonly RED="${ESC}[1;31m"
readonly GREEN="${ESC}[1;32m"
readonly YELLOW="${ESC}[1;33m"
readonly BLUE="${ESC}[1;34m"
readonly RESET="${ESC}[0m"

help() {
    cat <<'EOF' >&2
Usage:
    ./playbook/setup.sh [Options]

Setup consumer project to use playbook via submodule.

Creates in current directory:
    CLAUDE.md                        Imports @playbook/CLAUDE.md if missing
    AGENTS.md, GEMINI.md             Symlinks to CLAUDE.md
    .claude/agents/<agent>.md        Symlinks per subagent from playbook
    .claude/hooks/<hook>.sh          Symlinks per hook from playbook
    .claude/settings.json            Playbook hook wiring (managed by playbook)

Options:
    -h, -help                        Print help

Behavior:
    - Idempotent: re-running updates symlinks and refreshes settings.json
    - Non-destructive for symlinks: skips real files (non-symlinks); only
      prunes symlinks that point into playbook/symlink/
    - .claude/settings.json is wholly managed by playbook — project-level
      overrides (permissions, env, extra hooks) should go in
      .claude/settings.local.json, which Claude Code merges on top and is
      typically gitignored
    - Must be run from project root (directory containing playbook/ submodule)
    - Pure bash; no python/jq needed
    - macOS / Linux only
EOF
}

main() {
    load_arguments "$@"
    check_location
    link_claude_md
    link_cli_aliases
    link_subagents
    link_hooks
    wire_hooks_settings
    done_report
}

load_arguments() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
        -h | -help)
            help
            exit 0
            ;;
        *)
            die "Unknown argument: $1 (use -h for help)"
            ;;
        esac
        shift
    done
}

log() { echo "${BLUE}[INFO]${RESET} $*"; }
ok() { echo "  ${GREEN}✓${RESET} $*"; }
warn() { echo "  ${YELLOW}!${RESET} $*"; }
info() { echo "  → $*"; }
err() { echo "${RED}[ERROR]${RESET} $*" >&2; }
die() {
    err "$*"
    exit 1
}

check_location() {
    if [[ ! -d "playbook" ]]; then
        if [[ -f "README.md" ]] && grep -q "^# Shared Playbook" README.md 2>/dev/null; then
            err "你目前在 playbook/ 內，請回到消費端專案 root 執行："
            echo "  cd <your-project-root>"
            echo "  ./playbook/setup.sh"
        else
            err "找不到 'playbook/' 子目錄。請先加 submodule："
            echo "  git submodule add <playbook-repo-url> playbook"
        fi
        exit 1
    fi

    if [[ ! -f "playbook/CLAUDE.md" ]]; then
        err "'playbook/CLAUDE.md' 不存在，submodule 可能沒拉完："
        echo "  git submodule update --init --recursive"
        exit 1
    fi
}

link_claude_md() {
    log "[1/5] 專案 CLAUDE.md"
    if [[ ! -e CLAUDE.md ]]; then
        echo "@playbook/CLAUDE.md" >CLAUDE.md
        ok "建立 CLAUDE.md"
    elif [[ -L CLAUDE.md ]]; then
        warn "CLAUDE.md 是符號連結，跳過（可能是刻意設定）"
    elif grep -q "^@playbook/CLAUDE.md" CLAUDE.md; then
        ok "CLAUDE.md 已引用 playbook"
    else
        # Hard fail: agents/hooks 會被安裝，但 core prompt 不會載入 —
        # 這種「半啟用」是 silent failure，必須停下讓使用者處理。
        err "CLAUDE.md 已存在但未引用 @playbook/CLAUDE.md"
        echo "  playbook 的 core prompt 不會載入；為避免 agents/hooks 裝好卻無規則可循的" >&2
        echo "  半啟用狀態，請先擇一處理後再重跑 setup：" >&2
        echo "    1) 在 CLAUDE.md 最上面加一行：@playbook/CLAUDE.md" >&2
        echo "    2) 若是 CLI 產生的 init 檔，確認沒有衝突後手動合併" >&2
        echo "    3) 刻意不要載入 playbook？刪除 playbook submodule 或跳過 setup.sh" >&2
        exit 1
    fi
}

link_cli_aliases() {
    log "[2/5] 跨 CLI symlink (AGENTS.md / GEMINI.md)"
    local alias
    for alias in AGENTS.md GEMINI.md; do
        relink_to "CLAUDE.md" "$alias"
    done
}

link_subagents() {
    log "[3/5] 每個 subagent 獨立 symlink 到 .claude/agents/"
    mkdir -p .claude/agents

    clean_old_symlinks .claude/agents

    local linked=0 skipped=0 agent_src name target expected
    for agent_src in playbook/symlink/agents/*.md; do
        [[ -f "$agent_src" ]] || continue
        name="$(basename "$agent_src")"
        target=".claude/agents/$name"
        expected="../../playbook/symlink/agents/$name"

        if [[ -e "$target" ]]; then
            warn "$target 為真實檔（非 symlink），跳過"
            skipped=$((skipped + 1))
        else
            ln -s "$expected" "$target"
            ok "建立 $target"
            linked=$((linked + 1))
        fi
    done

    info "共 $linked 個已連結，$skipped 個跳過"
}

link_hooks() {
    log "[4/5] 每個 hook 獨立 symlink 到 .claude/hooks/"
    mkdir -p .claude/hooks

    clean_old_symlinks .claude/hooks

    local linked=0 skipped=0 hook_src name target expected
    for hook_src in playbook/symlink/hooks/*.sh; do
        [[ -f "$hook_src" ]] || continue
        name="$(basename "$hook_src")"

        # 跳過不是 hook 的檔案（但 _lib.sh 要保留——各 hook 透過
        # $HOOK_DIR/_lib.sh source 它；symlink 解析後 HOOK_DIR 仍是消費端的
        # .claude/hooks/，所以 _lib.sh 必須一起 symlink 過去）：
        #   - tests.sh → maintainer regression suite，不是 hook
        case "$name" in
            tests.sh) continue ;;
        esac

        target=".claude/hooks/$name"
        expected="../../playbook/symlink/hooks/$name"

        if [[ -e "$target" ]]; then
            warn "$target 為真實檔（非 symlink），跳過"
            skipped=$((skipped + 1))
        else
            ln -s "$expected" "$target"
            ok "建立 $target"
            linked=$((linked + 1))
        fi
    done

    info "共 $linked 個已連結，$skipped 個跳過"
}

wire_hooks_settings() {
    log "[5/5] 套用 playbook hooks wiring 到 .claude/settings.json"
    mkdir -p .claude

    local target=".claude/settings.json"

    if [[ -L "$target" ]]; then
        warn "$target 是 symlink（可能是刻意設定），跳過"
        return 0
    fi

    if [[ -e "$target" && ! -f "$target" ]]; then
        warn "$target 不是一般檔案，跳過"
        return 0
    fi

    # Inline wiring — the source of truth for what playbook manages in
    # consumer .claude/settings.json. Update here when adding/removing a
    # hook; bump guides/hooks-cookbook.md in the same commit.
    #
    # Execution notes:
    # - Claude Code runs matching hooks in parallel; order here is for
    #   readability, not execution sequence. Any hook exiting 2 blocks.
    # - pre-commit-test fires on every `git commit` even if dangerous-bash
    #   would block — gate inside the slow hook or split matchers if needed.
    # - Each hook must be self-contained; don't assume siblings ran first.
    local rendered
    rendered='{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write|Edit|MultiEdit",
        "hooks": [
          { "type": "command", "command": "bash .claude/hooks/secret-guard.sh" },
          { "type": "command", "command": "bash .claude/hooks/migration-warn.sh" }
        ]
      },
      {
        "matcher": "Bash",
        "hooks": [
          { "type": "command", "command": "bash .claude/hooks/secret-guard.sh" },
          { "type": "command", "command": "bash .claude/hooks/dangerous-bash.sh" },
          { "type": "command", "command": "bash .claude/hooks/pre-commit-test.sh" }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Write|Edit|MultiEdit",
        "hooks": [
          { "type": "command", "command": "bash .claude/hooks/auto-format.sh" }
        ]
      }
    ]
  }
}'

    if [[ -f "$target" ]]; then
        if [[ "$(cat "$target")" == "$rendered" ]]; then
            ok "$target 已是 playbook 最新版本"
            return 0
        fi
        warn "$target 已存在且與 playbook 版本不同"
        info "本 setup 將 overwrite 為 playbook hooks wiring；"
        info "專案自訂 settings 請放 .claude/settings.local.json（Claude Code 原生合併，優先序更高）"
    fi

    printf '%s\n' "$rendered" > "$target"
    ok "寫入 $target"
}

clean_old_symlinks() {
    local dir="$1" f target removed=0
    for f in "$dir"/*; do
        [[ -L "$f" ]] || continue
        target="$(readlink "$f")"
        case "$target" in
            */playbook/symlink/*) ;;
            *) continue ;;
        esac
        rm "$f"
        removed=$((removed + 1))
    done
    [[ $removed -eq 0 ]] || info "清掉 $dir/ 下 $removed 個舊 playbook symlink"
}

relink_to() {
    local expected="$1" target="$2"
    if [[ -L "$target" ]]; then
        rm "$target"
        ln -s "$expected" "$target"
        ok "更新 $target"
        return 0
    elif [[ -e "$target" ]]; then
        warn "$target 存在且不是 symlink，跳過"
        return 1
    else
        ln -s "$expected" "$target"
        ok "建立 $target"
        return 0
    fi
}

done_report() {
    # 盤點核心資產是否完整 — 消費端如果有既有真實檔，setup 只會跳過不覆寫，
    # 可能出現「看起來跑完了但關鍵資產缺失」的半啟用。提示使用者檢查。
    local missing=()
    local expected_agent expected_hook
    for agent_src in playbook/symlink/agents/*.md; do
        [[ -f "$agent_src" ]] || continue
        expected_agent=".claude/agents/$(basename "$agent_src")"
        [[ -L "$expected_agent" ]] || missing+=("$expected_agent")
    done
    for hook_src in playbook/symlink/hooks/*.sh; do
        [[ -f "$hook_src" ]] || continue
        case "$(basename "$hook_src")" in tests.sh) continue ;; esac
        expected_hook=".claude/hooks/$(basename "$hook_src")"
        [[ -L "$expected_hook" ]] || missing+=("$expected_hook")
    done
    [[ -f .claude/settings.json ]] || missing+=(".claude/settings.json")

    echo
    if (( ${#missing[@]} > 0 )); then
        warn "核心資產未完整安裝（${#missing[@]} 項）— 可能是既有真實檔阻擋 symlink："
        for m in "${missing[@]}"; do echo "    - $m" >&2; done
        info "請評估是否保留消費端既有版本；不保留時刪除後重跑 setup"
    fi

    log "Done. 驗證："
    echo "  ls -la CLAUDE.md AGENTS.md GEMINI.md .claude/agents/ .claude/hooks/ .claude/settings.json"
    echo "  claude  # 啟動 Claude Code，確認 subagent 與 hooks 可用"
    echo
    info "要客製 hooks 行為（可選；放 repo 內，commit 進去供團隊共用）："
    echo "    cp playbook/templates/playbook-hooks.conf.example .claude/playbook-hooks.conf"
}

main "$@"
