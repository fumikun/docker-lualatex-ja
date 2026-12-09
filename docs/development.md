# 開発ガイド

[README に戻る](../README.md)

イメージと Composite Action を保守する人向けの手順です。

## ローカルでのテスト

Linux の Docker ホストで、リポジトリのルートから実行します。

```sh
docker build --pull -t lualatex-ja:dev .
bash tests/smoke.sh lualatex-ja:dev
```

第 2 引数に PDF の出力先を指定すると、生成された `lualatex.pdf` を保存できます。
テストは一時ディレクトリで行われ、ネットワークなしで実行されます。
`tests/sample/` を LuaLaTeX（latexmk + biber）でビルドし、PDF の生成、
参照・文献の解決、欠落グリフがないことを確認します。

## Action の確認

CI は `uses: ./` で Composite Action を実行します。手元で確認する場合は
`image` にローカルイメージを指定してください。

```sh
GITHUB_WORKSPACE="$PWD" LATEX_IMAGE=lualatex-ja:dev \
LATEX_WORKING_DIRECTORY=tests/sample LATEX_RUN=latexmk \
GITHUB_ACTION_PATH="$PWD" bash scripts/action.sh
```

## CI と公開

[ワークフロー](../.github/workflows/ci.yml) は次のように動作します。

| トリガー | ビルド・テスト | GHCR への公開 |
| --- | --- | --- |
| Pull Request | する（README と docs のみの変更は除外） | しない |
| `main` への push | する | `sha-<full-commit-sha>` タグ |
| `v*` タグの push | する | `0.1.0`, `0.1`, `latest` などのタグ |
| 手動実行 | する | しない |

公開されるのはテストが成功したあとだけです。PR と `main` では BuildKit のキャッシュを
GitHub Actions キャッシュから読み書きします。

## リリース手順

1. `action.yml` の `image` 既定値と `README.md` の例を新しいバージョンに更新する。
2. `main` の CI が成功していることを確認する。
3. タグを打って push する。

```sh
git switch main
git pull --ff-only
git tag -a v0.1.0 -m "Release v0.1.0"
git push origin v0.1.0
```

タグ付きの実行では、`action.yml` の既定値とタグが一致しない場合に失敗します。
公開後は GHCR のパッケージを public に設定し、匿名で pull できることを確認してください。
同じバージョンのタグは再利用しないでください。

APT のパッケージ版は固定していません。同じコミットからでもビルドごとに差が出ることがあります。
