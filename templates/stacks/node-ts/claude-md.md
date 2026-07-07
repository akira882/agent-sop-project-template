<!-- project-init が package manager（npm / pnpm / yarn）に応じてコマンドを置換する -->

## commands

```bash
# 依存インストール
npm ci            # package-lock.json が無い場合は npm install

# リント
npm run lint

# テスト
npm test

# ビルド
npm run build

# 型チェック（tsconfig がある場合）
npx tsc --noEmit
```

## quality-gates

- `npm run lint` がエラーゼロで通ること（ESLint 警告は原則ゼロを目指す）
- `npx tsc --noEmit` が型エラーゼロで通ること
- `npm test` が全件成功すること（新規コードには対応するテストを追加する）
- `npm run build` が成功すること
- 上記すべてをコミット前にローカルで確認する

## conventions

- ファイル名は kebab-case、型・クラスは PascalCase、変数・関数は camelCase
- ソースは `src/`、テストは `src/**/*.test.ts` または `tests/` に配置
- フォーマッタは Prettier（設定はリポジトリの `.prettierrc` に従う）
- `any` の使用は原則禁止。やむを得ない場合は理由をコメントで残す
- 依存追加は最小限にし、追加時は lockfile を必ずコミットする
