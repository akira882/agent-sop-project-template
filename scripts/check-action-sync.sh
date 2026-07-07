#!/usr/bin/env bash
# templates/stacks/*/ci.yml（vetted-actions コメント含む）の action SHA が、
# Dependabot が更新する単一参照ファイル .github/workflows/pinned-actions-reference.yml と
# 一致するかを検証する。不一致＝Dependabot 更新への追従漏れとして CI を失敗させる。
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REF_FILE="$ROOT/.github/workflows/pinned-actions-reference.yml"
PATTERN='[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+@[0-9a-f]{40}'

if [[ ! -f "$REF_FILE" ]]; then
  echo "ERROR: 参照ファイルが存在しない: $REF_FILE"
  exit 1
fi

errors=0
for file in "$ROOT"/templates/stacks/*/ci.yml; do
  while IFS= read -r entry; do
    action="${entry%@*}"
    sha="${entry#*@}"
    expected="$(grep -Eo "$PATTERN" "$REF_FILE" | awk -F@ -v a="$action" '$1 == a { print $2; exit }')"
    rel="${file#"$ROOT"/}"
    if [[ -z "$expected" ]]; then
      echo "ERROR: $rel: $action は参照ファイルに登録されていない"
      errors=$((errors + 1))
    elif [[ "$sha" != "$expected" ]]; then
      echo "ERROR: $rel: $action の SHA が参照と不一致（期待: $expected / 実際: $sha）"
      errors=$((errors + 1))
    fi
  done < <(grep -Eo "$PATTERN" "$file")
done

if (( errors > 0 )); then
  echo "SHA同期チェック失敗: $errors 件。pinned-actions-reference.yml が更新された場合は templates/stacks/*/ci.yml も同じ SHA に更新すること。"
  exit 1
fi
echo "SHA同期チェックOK: templates/stacks/*/ci.yml の全 action SHA が参照ファイルと一致"
