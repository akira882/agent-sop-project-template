# CLAUDE.md

## プロジェクト

**{{PROJECT_NAME}}** — （プロジェクト名と概要1〜2行を**人間が手動で**記入する。`/project-init` はマーカー区間の外を変更しないため、ここは自動では埋まらない）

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
- `sops/` 配下の SOP を変更した場合は `bash scripts/validate-all.sh` の実行が必須。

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
