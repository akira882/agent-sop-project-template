<!-- project-init が必要に応じてコマンドを置換する（Go は標準ツールチェーンのみで完結） -->

## commands

```bash
# 静的解析
go vet ./...

# ビルド
go build ./...

# テスト
go test ./...

# フォーマット
gofmt -l -w .
```

## quality-gates

- `go vet ./...` が警告ゼロで通ること
- `gofmt -l .` の出力が空であること（フォーマット済み）
- `go build ./...` が成功すること
- `go test ./...` が全件成功すること（新規コードには対応するテストを追加する）
- 上記すべてをコミット前にローカルで確認する

## conventions

- パッケージ名は小文字1語、エクスポート識別子は PascalCase、非公開は camelCase
- コマンドは `cmd/<name>/main.go`、共有コードは `internal/` または `pkg/` に配置
- エラーは握りつぶさず `fmt.Errorf("...: %w", err)` でラップして返す
- テストは同一パッケージ内の `_test.go`、テーブル駆動テストを基本とする
- 依存追加後は `go mod tidy` を実行し `go.mod` / `go.sum` をコミットする
