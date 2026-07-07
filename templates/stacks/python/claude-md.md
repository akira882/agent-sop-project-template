<!-- project-init が package manager（pip / uv / poetry）に応じてコマンドを置換する -->

## commands

```bash
# 依存インストール
pip install -e ".[dev]"   # pyproject.toml が無い場合は pip install -r requirements.txt

# リント・フォーマット
ruff check .
ruff format .

# テスト
pytest
```

## quality-gates

- `ruff check .` が警告ゼロで通ること
- `ruff format --check .` で差分が出ないこと
- `pytest` が全件成功すること（新規コードには対応するテストを追加する）
- 公開関数には型ヒントを付け、可能なら mypy 等で検証する
- 上記すべてをコミット前にローカルで確認する

## conventions

- モジュール・関数は snake_case、クラスは PascalCase、定数は UPPER_SNAKE_CASE
- パッケージは `src/` レイアウト、テストは `tests/` に配置
- フォーマッタ・リンタは ruff に統一（行長等の設定は `pyproject.toml` に従う）
- 依存は `pyproject.toml` で管理し、requirements.txt との二重管理を避ける
- 仮想環境（`.venv/`）をリポジトリ直下に作成し、コミットしない
