#!/bin/bash
# SessionStart hook: remind the user to bootstrap if not initialized.
# Always exits 0 because a hook must never block the session.

MARKER=".agents/bootstrap.json"

if [ -f "$MARKER" ]; then
    stack=$(grep -o '"stack"[[:space:]]*:[[:space:]]*"[^"]*"' "$MARKER" | head -1 | sed 's/.*"\([^"]*\)"$/\1/')
    initialized=$(grep -o '"initialized_at"[[:space:]]*:[[:space:]]*"[^"]*"' "$MARKER" | head -1 | sed 's/.*"\([^"]*\)"$/\1/')
    echo "✅ 初期化済み: stack=${stack:-unknown} (${initialized:-日時不明})。スタック変更は /project-init で mode: reconfigure を指定してください。"
else
    echo "⚠️ このプロジェクトは未初期化です。Claude Code で /project-init を実行すると、スタックに合わせて CI・CLAUDE.md・.gitignore が自動生成されます。"
fi

exit 0
