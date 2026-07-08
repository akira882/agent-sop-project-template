# CLAUDE.md

## プロジェクト

**{{PROJECT_NAME}}** — {{PROJECT_SUMMARY}}
<!-- 上の行の {{...}} プレースホルダーは /project-init が初回実行時に1回だけ置換する。置換後は人間が自由に編集してよい -->

## .agents/ の運用

- `.agents/summary/` … セッション要約。**コミットする**（次セッションへの引き継ぎ資産）。
- `.agents/planning/` … 計画・設計メモ。**コミットする**（意思決定の途中経過を残す）。
- `.agents/scratchpad/` … 一時ファイル置き場。**コミットしない**（.gitignore 済み）。

## コミット規約

- Conventional Commits に従う（`feat:` `fix:` `docs:` `chore:` など）。
- **エージェントは `git push` を絶対に実行しない。** push は常に人間が行う。理由: レビュー前の変更が公開リポジトリやCIに到達するのを防ぐため。

## 意思決定の記録

- アーキテクチャ・方針・不可逆な変更の決定は `/adr-new` で `docs/adr/` に記録する。

## セッション運用

- セッション終了時は `/session-close` を実行し、成果と引き継ぎを `.agents/summary/` に残す。
- **ファイル変更を伴う作業をしたセッションでは、ユーザーが終了・休憩・別作業への移行を示唆した時点で、エージェントは `/session-close` の実行を必ず提案すること**（実行を思い出す責任はユーザーではなくエージェントが持つ）。
- セッション開始時のバナー（`scripts/check-bootstrap.sh`）に「前回の次の1アクション」が表示される。ユーザーから指示がない場合、エージェントはまずこのアクションへの着手を提案する。
- `sops/` 配下の SOP を変更した場合は `bash scripts/validate-all.sh` の実行が必須。
- 独自 SOP はライフサイクル境界（init / 意思決定 / close）のみ。開発工程の SOP（要求定義・タスク分解・実装）は自作せず upstream プラグインを使う（理由と経緯は `docs/adr/0002` を参照）。

## セキュリティ上の注意（受容済みリスク）

- `scripts/` 配下のスクリプトは `.claude/settings.json` の許可リストで自動実行される。そのため **`scripts/` の変更は必ず人間がレビューしてからコミットする**こと。エージェントが `scripts/` を書き換える場合は変更理由を明示し、勝手にコミットしない。

---

<!-- STACK-CONFIG:BEGIN commands -->
（未設定 — /project-init を実行すると生成されます）
<!-- STACK-CONFIG:END commands -->

<!-- STACK-CONFIG:BEGIN quality-gates -->
（未設定 — /project-init を実行すると生成されます）
<!-- STACK-CONFIG:END quality-gates -->

<!-- STACK-CONFIG:BEGIN conventions -->
（未設定 — /project-init を実行すると生成されます）
<!-- STACK-CONFIG:END conventions -->
