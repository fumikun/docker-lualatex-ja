# docker-lualatex-ja

日本語 LuaLaTeX 文書をビルドするための Docker イメージと GitHub Action（Composite Action）です。
`ltjsreport` / `luatexja-preset`（haranoaji）/ biber / latexmk を含みます。


## 含まれるもの

- Ubuntu 26.04 + APT 版 TeX Live（LuaTeX-ja / `ltjsreport` / `luatexja-preset`）
- フォント: Harano Aji, IPAex, Noto CJK
- biber, latexmk
- GitHub Actions 用の Composite Action（`action.yml`）
- 動作確認用サンプル（`tests/sample/`）

`linux/amd64` のみ対応します。`texlive-full` ではありません。

## 使い方

### Docker

文書ディレクトリ（`.latexmkrc` がある場所）で実行します。

```sh
docker run --rm \
  --user "$(id -u):$(id -g)" \
  --volume "$PWD:/work" \
  ghcr.io/fumikun/lualatex-ja:0.1.0
```

既定のコマンドは `latexmk` です。出力は文書ディレクトリに書き出されます。

### GitHub Actions

Linux の Docker が使えるランナー（`ubuntu-26.04` など）で使用します。

```yaml
steps:
  - uses: actions/checkout@v7
    with:
      persist-credentials: false
  - uses: fumikun/docker-lualatex-ja@v0.1.0
    with:
      working-directory: docs/thesis
      run: |
        lualatex -interaction=nonstopmode -halt-on-error -output-directory=build main.tex
        lualatex -interaction=nonstopmode -halt-on-error -output-directory=build main.tex
  - uses: actions/upload-artifact@v7
    with:
      name: document
      path: docs/thesis/build/main.pdf
      if-no-files-found: error
```

入力:

| 入力 | 既定値 | 説明 |
| --- | --- | --- |
| `image` | `ghcr.io/fumikun/lualatex-ja:0.1.0` | 使用するイメージ（タグまたはダイジェスト） |
| `working-directory` | `.` | ワークスペース内の文書ディレクトリ |
| `run` | `latexmk` | コンテナ内で実行する Bash スクリプト |

Action はワークスペース全体を `/work` にマウントし、ランナーの UID/GID で実行します。
コンテナのネットワークは無効です。

## イメージタグ

| タグ | 内容 |
| --- | --- |
| `0.1.0` | リリース版（推奨） |
| `0.1` | マイナーバージョン系列の最新 |
| `latest` | 最新の安定版 |
| `sha-<commit>` | `main` の各コミット |

再現性が必要な場合はタグではなくダイジェストを指定してください。

## 開発

イメージの変更、テスト、リリース手順は [docs/development.md](docs/development.md) を参照してください。
