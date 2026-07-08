# agent-sop-project-template

> ## 🔄 このプロジェクトに戻ってきた人は、これだけ
>
> 1. `cd <プロジェクトフォルダ>`
> 2. `claude` と打つ
> 3. 起動時に表示される「▶ 次の1アクション」に従う（表示は自動。何も思い出さなくてよい）

- **Agent-SOP 準拠**: エージェントの作業手順を `sops/*.sop.md`（英語・機械可読）として同梱し、再現性のある開発運用を最初から組み込んだプロジェクトテンプレートです。
- **スタック自己最適化**: 初期化時にスタック（node-ts / python / go / rust / generic）を自動判定・選択し、CLAUDE.md・.gitignore・CI をそのスタック向けに書き換えます。
- **Claude Code 最適化**: スラッシュコマンド・`.agents/` 運用・コミット規約など、Claude Code での日常運用に必要な足回りを全部入りで提供します。

## クイックスタート（3手順）

1. このテンプレートからリポジトリを作成し、ローカルに clone する（どちらか1つ）

   ```bash
   # 方法A: コマンド1発（作成と clone を同時に行う）
   gh repo create my-project --template akira882/agent-sop-project-template --private --clone
   cd my-project

   # 方法B: GitHub の Web UI で「Use this template」→ 作成後に clone
   git clone https://github.com/<owner>/my-project.git
   cd my-project
   ```

2. clone したフォルダの中で Claude Code を起動する

   ```
   claude
   ```

3. プロジェクト初期化コマンドを入力する

   ```
   /project-init
   ```

これだけで、スタック検出 → CLAUDE.md / .gitignore / CI の生成 → `.agents/bootstrap.json` の記録まで完了します。

## 日常運用ループ（覚えることは実質ゼロ）

| いつ | すること | 起きること |
|---|---|---|
| 作業を始める | `claude` と打つだけ | バナーが「前回の次の1アクション」「未push/未コミット」を自動表示する |
| 作業中 | 普通に開発する | 重要な決定をしたらエージェントが `/adr-new` を案内する |
| 作業を終える | エージェントの提案に「はい」と答える | `/session-close` が要約と「次の1アクション」を `.agents/summary/` に残す |

`/session-close` を忘れても、次回起動時のバナーが「引き継ぎが N 日前のものです」と教えてくれます。

## 仕組み: 二層構造

このテンプレートは「不変コア層」と「スタック層」の二層で構成されます。

| 層 | 中身 | 誰が書くか | 変更頻度 |
|---|---|---|---|
| 不変コア層 | SOP群 / スラッシュコマンド / ADR運用 / コミット規約 / `.agents/` 運用 / CIセキュリティ姿勢 | テンプレート（人間がメンテ） | 低い |
| スタック層 | CLAUDE.md のマーカー区間（commands / quality-gates / conventions）/ .gitignore のマーカー区間 / スタック別CI | `/project-init` SOP が生成 | スタック変更時のみ |

対応スタック: **node-ts / python / go / rust / generic** の5種。

## 収録SOP

| SOP | 一言 | 起動コマンド |
|---|---|---|
| project-init | スタックを判定し、CLAUDE.md / .gitignore / CI を生成・再構成する | `/project-init` |
| adr-new | アーキテクチャ決定を対話で聞き取り `docs/adr/` に連番で記録する | `/adr-new` |
| session-close | セッションの成果を `.agents/summary/` に要約し、次回への引き継ぎを残す | `/session-close` |

## ディレクトリ構成

```
.
├── .agents/                 # エージェント作業領域（summary/planning はコミット、scratchpad はしない）
│   └── bootstrap.json       # 初期化マーカー（/project-init が生成。テンプレート時点では存在しない）
├── .claude/
│   └── commands/            # スラッシュコマンド（/project-init /adr-new /session-close）
├── .github/
│   └── workflows/           # CI（SHA-pin / contents:read / persist-credentials:false）
├── docs/
│   └── adr/                 # アーキテクチャ決定記録（NNNN-kebab-title.md）
├── scripts/                 # 検証・フック用スクリプト（validate-sop.sh / validate-all.sh / check-bootstrap.sh / check-action-sync.sh）
├── sops/                    # Agent-SOP 本体（英語 .sop.md）
├── templates/
│   ├── adr/                 # ADRテンプレート
│   └── stacks/<stack>/      # スタック別のCLAUDE.md断片・gitignore断片・CI断片
├── AGENTS.md                # 汎用エージェント向けガイド（英語）
├── CLAUDE.md                # Claude Code 向け指示（不変コア＋マーカー3区間）
├── CODEASSIST.md            # 上流 code-assist SOP が読む制約ファイル（英語）
└── README.md                # このファイル
```

## 言語ポリシー

| 対象 | 言語 | 理由 |
|---|---|---|
| 運用文書（README / CLAUDE.md / docs/adr/） | 日本語 | 人間のオーナーが読む文書のため |
| スラッシュコマンド（`.claude/commands/`） | description は日本語 / 本文は英語 | description は人間がコマンド一覧で読む。本文はエージェントへの実行指示のため英語 |
| `sops/*.sop.md` | 英語 | upstream（strands-agents/agent-sop）の慣習と検証ツールに準拠するため |
| AGENTS.md / CODEASSIST.md | 英語 | 外部エージェント・上流 SOP（codebase-summary / code-assist）が直接読むファイルのため |

## 上級者向け: 上流 PDD パイプラインの導入

要求定義 → 設計 → 実装計画まで含む上流の Agent-SOP パイプラインを使う場合はプラグインを導入します。

```
claude plugin marketplace add strands-agents/agent-sop
claude plugin install agent-sops@agent-sop
```

MCP サーバーとして本リポジトリの SOP を配信する場合:

```
claude mcp add agent-sops -- uvx strands-agents-sops mcp --sop-paths ./sops
```

## FAQ

**Q. あとからスタックを変更したい**
A. `.agents/bootstrap.json` が存在する状態で `/project-init` を実行すると再初期化は一旦停止して確認されるので、`mode: reconfigure` を指定して再実行してください。マーカー区間だけが安全に書き換えられます。

   ```
   /project-init mode=reconfigure stack=node-ts
   ```

**Q. SOP を自作したい**
A. `sops/` に英語で `.sop.md` を追加し、`bash scripts/validate-sop.sh sops/<name>.sop.md` で仕様準拠を検証してください。

**Q. エージェントがコミットまでしてくれたが、push は？**
A. push は常に人間が実行します。エージェント・SOP は `git push` を禁止されています（レビュー前の公開を防ぐため）。
