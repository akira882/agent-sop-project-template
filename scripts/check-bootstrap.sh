#!/bin/bash
# SessionStart hook: 再開バナー。
# 「前回どこまで進んだか・次に何をするか」を記憶ではなく文書から復元して表示する。
# 常に exit 0（フックがセッションを止めてはならない）。
# 表示順: 初期化状態 → スタック乖離 → 前回の次の1アクション → 閉じ忘れ/未push警告 → テンプレート更新通知

MARKER=".agents/bootstrap.json"
SUMMARY_DIR=".agents/summary"
TEMPLATE_REPO="akira882/agent-sop-project-template"

json_field() {
    grep -o "\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" "$MARKER" 2>/dev/null | head -1 | sed 's/.*"\([^"]*\)"$/\1/'
}

# --- 1. 初期化状態 ---
if [ -f "$MARKER" ]; then
    stack=$(json_field stack)
    initialized=$(json_field initialized_at)
    echo "✅ 初期化済み: stack=${stack:-unknown} (${initialized:-日時不明})。スタック変更は /project-init で mode: reconfigure を指定してください。"
else
    echo "⚠️ このプロジェクトは未初期化です。Claude Code で /project-init を実行すると、スタックに合わせて CI・CLAUDE.md・.gitignore が自動生成されます。"
fi

# --- 2. スタック乖離検知: generic のままだがマニフェストが現れた場合 ---
if [ "${stack:-}" = "generic" ]; then
    detected=""
    [ -f "package.json" ] && detected="node-ts (package.json)"
    [ -z "$detected" ] && { [ -f "pyproject.toml" ] || [ -f "requirements.txt" ]; } && detected="python (pyproject.toml/requirements.txt)"
    [ -z "$detected" ] && [ -f "go.mod" ] && detected="go (go.mod)"
    [ -z "$detected" ] && [ -f "Cargo.toml" ] && detected="rust (Cargo.toml)"
    if [ -n "$detected" ]; then
        echo "⚠️ ${detected} を検出しましたが、初期化は generic のままです。/project-init mode=reconfigure で再構成できます。"
    fi
fi

# --- 3. 前回サマリの「次の1アクション」 ---
# サマリのファイル名は SOP 契約で YYYY-MM-DD-topic.md（空白・改行なし）のため ls -t で安全
# shellcheck disable=SC2012
latest_summary=$(ls -t "$SUMMARY_DIR"/*.md 2>/dev/null | head -1)
if [ -n "$latest_summary" ]; then
    echo ""
    echo "📌 前回の引き継ぎ: $(basename "$latest_summary")"
    next_action=$(awk '/^## 次の1アクション/{flag=1; next} /^## /{flag=0} flag && NF' "$latest_summary")
    if [ -n "$next_action" ]; then
        echo "▶ 次の1アクション:"
        echo "$next_action"
    fi
    # 7日以上古ければ注意（date -r は macOS/BSD、-c は GNU にないため両対応で試す）
    now_epoch=$(date +%s)
    file_epoch=$(stat -f %m "$latest_summary" 2>/dev/null || stat -c %Y "$latest_summary" 2>/dev/null || echo "$now_epoch")
    age_days=$(( (now_epoch - file_epoch) / 86400 ))
    if [ "$age_days" -ge 7 ]; then
        echo "ℹ️ この引き継ぎは ${age_days} 日前のものです。前回 /session-close を忘れた可能性があります。"
    fi
elif git rev-parse HEAD >/dev/null 2>&1 && [ -f "$MARKER" ]; then
    echo "ℹ️ セッション要約がまだありません。作業を終えるときは /session-close を実行してください。"
fi

# --- 4. 未push・未コミットの可視化 ---
if git rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
    unpushed=$(git log '@{u}..HEAD' --oneline 2>/dev/null | wc -l | tr -d ' ')
    if [ "${unpushed:-0}" -gt 0 ]; then
        echo "📤 未pushコミットが ${unpushed} 件あります（push は人間が実行します）。"
    fi
fi
if ! git diff --quiet 2>/dev/null || ! git diff --cached --quiet 2>/dev/null; then
    echo "📝 未コミットの変更があります。区切りが付いたら /session-close で要約とコミットを残せます。"
fi

# --- 5. テンプレート更新通知（オフライン・gh未認証なら黙ってスキップ） ---
if [ -f "VERSION" ] && command -v gh >/dev/null 2>&1; then
    local_version=$(tr -d '[:space:]' < VERSION)
    remote_version=$(gh api --cache 24h "repos/${TEMPLATE_REPO}/contents/VERSION" -q '.content' 2>/dev/null | base64 -d 2>/dev/null | tr -d '[:space:]')
    if [ -n "$remote_version" ] && [ -n "$local_version" ] && [ "$remote_version" != "$local_version" ]; then
        echo "🔔 テンプレートが v${remote_version} に更新されています（このリポジトリは v${local_version}）。差分: https://github.com/${TEMPLATE_REPO}/releases"
    fi
fi

exit 0
