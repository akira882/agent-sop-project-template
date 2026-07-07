<!-- project-init が必要に応じてコマンドを置換する（Rust は cargo に統一） -->

## commands

```bash
# フォーマットチェック
cargo fmt --all -- --check

# リント
cargo clippy --all-targets -- -D warnings

# ビルド
cargo build

# テスト
cargo test
```

## quality-gates

- `cargo fmt --all -- --check` で差分が出ないこと
- `cargo clippy --all-targets -- -D warnings` が警告ゼロで通ること
- `cargo test` が全件成功すること（新規コードには対応するテストを追加する）
- `unsafe` ブロックは原則禁止。必要な場合は理由をコメントで残す
- 上記すべてをコミット前にローカルで確認する

## conventions

- クレート・モジュールは snake_case、型・トレイトは PascalCase、定数は UPPER_SNAKE_CASE
- バイナリは `src/main.rs` / `src/bin/`、ライブラリは `src/lib.rs` に配置
- エラーは `Result` で返し、`unwrap()` / `expect()` はテスト以外で使わない
- フォーマッタは rustfmt（設定は `rustfmt.toml` に従う）
- 依存追加後は `Cargo.lock` を必ずコミットする
