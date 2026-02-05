# docs/02_basic_description.md ; uvの基本説明と使い方
> ### uv（Astral）超入門：初回セットアップと次回以降の運用チートシート<br>
> Python 初心者でも迷わない、**最短で環境をつくる**ための実用手順。Windows / macOS / Linux でほぼ共通。

---

## 0) uvって何？

* Python の**高速**パッケージ＆プロジェクト管理ツール（Rust製）。
* `pip` / `pip-tools` / `virtualenv` / `pyenv` / `pipx` / 一部 `poetry` 相当の機能を**ひとつに統合**。
* デフォルトで **仮想環境（.venv）前提** 、**ロックファイル（uv.lock）** で再現性を担保。

---

## 1) 初回セットアップ（インストール〜最小プロジェクト）

### 1-1. uv のインストール

**Windows (PowerShell)**

```ps1
# 推奨（単一バイナリ）。管理者権限は不要。
irm https://astral.sh/uv/install.ps1 | iex
uv --version
```

**macOS / Linux (bash/zsh)**

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
uv --version
```

> VS Code で使う場合は、`uv --version` がターミナルで通ることを確認。通らなければ PATH を再読み込み（シェル再起動）。

### 1-2. 新規プロジェクト作成

```bash
# フォルダを作って中に入る（例）
mkdir hello-uv && cd hello-uv

# プロジェクト初期化（アプリ想定）
uv init --app

# もしくは最小構成（余計なファイルを作らない）
# uv init --bare
```

* `.venv/` と `pyproject.toml` が作成される。
* Git で管理したければ Git を入れてから：

```bash
# 既に Git を入れているなら（初期化＋.gitignore 等）
uv init --vcs git
# Git 使わないなら
# uv init --vcs none
```

### 1-3. Python バージョンの用意と固定

```bash
# 指定バージョンをインストール（複数OK）
uv python install 3.12

# このプロジェクトで使う Python を固定
uv python pin 3.12
# → .python-version が作られ、以後 uv コマンドはこの版を使う
```

### 1-4. 依存を追加・同期

```bash
# 依存を追加（例：FastAPI と Uvicorn）
uv add fastapi uvicorn

# 環境を同期（.venv 作成/更新、uv.lock 生成/更新）
uv sync
```

> **ポイント**：`uv add` は `pyproject.toml` に書き込み、`uv sync` が `.venv` と `uv.lock` を整える。

### 1-5. 動かしてみる

```bash
# 1) uv 経由で実行（仮想環境の有無を気にしない）
uv run python -c "print('hello uv')"

# 2) もしくは .venv をアクティブ化して実行
# Windows
.venv\Scripts\activate
python -c "print('hello uv')"
# macOS/Linux
source .venv/bin/activate
```

---

## 2) 次回以降の基本フロー（既存プロジェクトを開く）

1. プロジェクトに入る

   ```bash
   cd hello-uv
   ```
2. 仮想環境を作る／更新（初回 or 依存が変わったとき）

   ```bash
   uv sync
   ```
3. 実行

   ```bash
   # 推奨：uv 経由
   uv run python app.py

   # あるいは .venv を有効化してから
   source .venv/bin/activate  # Windowsは .venv\Scripts\activate
   python app.py
   ```

> 新しい開発マシンでも、**`uv sync` 一発で再現**できる（`pyproject.toml` と `uv.lock` が前提）。

---

## 3) 代表レシピ（よく使う操作）

### 3-1. 依存の追加・削除

```bash
uv add numpy pandas
uv remove pandas
uv sync   # 変更を反映
```

### 3-2. requirements.txt との往復

```bash
# 既存 requirements.txt を一度だけ取り込む
uv pip install -r requirements.txt
uv lock   # uv.lock を作る

# 逆方向（配布用に requirements.txt を出したい）
uv pip compile pyproject.toml -o requirements.txt
```

### 3-3. ツール実行（CLIツールをプロジェクト外でも）

```bash
# ツールをインストールして PATH から使う（例: ruff）
uv tool install ruff
ruff --version
```

### 3-4. キャッシュ・クリーン

```bash
uv cache prune
```

---

## 4) VS Code 連携のミニTips

* コマンドパレット → **Python: Select Interpreter** → `.venv` を選択。
* `uv run` を使えば、**.venv アクティベート不要**で実行可能。
* マルチマシン運用（Windows/WSL/macOS）では、`uv python pin` でマイナーバージョン固定が安定。

---

## 5) つまずき対策

* `uv init` で Git 初期化が走らない：

  * **Git が未インストール**、または **PATH が通っていない**可能性。
  * 代替：`uv init --vcs none` で無効化／`uv init --vcs git` で強制（Git必須）。
* `uv` が見つからない：

  * シェルを再起動、もしくはインストーラが表示した PATH 追記を反映。
* 会社ネットワーク：

  * プロキシや社内ミラーの設定が必要な場合あり（`uv config` / 環境変数で対応）。

---

## 6) 運用方針（最低限のベストプラクティス）

* リポジトリには **`pyproject.toml` と `uv.lock` をコミット**。
* CI でも `uv sync && uv run -m pytest` のように **uv 前提**で統一。
* Python バージョンは **`.python-version` で固定**（`uv python pin`）。
* プロジェクト直下に **`.venv/`**（デフォルト）で環境が完結するように。

---

### 付録：最小サンプル

```toml
# pyproject.toml（抜粋）
[project]
name = "hello-uv"
version = "0.1.0"
dependencies = ["fastapi", "uvicorn"]
requires-python = ">=3.12"
```

```bash
uv sync
uv run python -c "import fastapi, uvicorn; print('OK')"
```

---

## 参考リンク（一次情報・良質チュートリアル）

* uv 公式トップ： [https://docs.astral.sh/uv/](https://docs.astral.sh/uv/)
* インストール： [https://docs.astral.sh/uv/getting-started/installation/](https://docs.astral.sh/uv/getting-started/installation/)
* First steps： [https://docs.astral.sh/uv/getting-started/first-steps/](https://docs.astral.sh/uv/getting-started/first-steps/)
* プロジェクト運用ガイド： [https://docs.astral.sh/uv/guides/projects/](https://docs.astral.sh/uv/guides/projects/)
* `uv init` の概念と挙動： [https://docs.astral.sh/uv/concepts/projects/init/](https://docs.astral.sh/uv/concepts/projects/init/)
* 仮想環境の考え方： [https://docs.astral.sh/uv/pip/environments/](https://docs.astral.sh/uv/pip/environments/)
* 依存の宣言とロック： [https://docs.astral.sh/uv/pip/dependencies/](https://docs.astral.sh/uv/pip/dependencies/)
* Real Python: Managing Python Projects With uv： [https://realpython.com/python-uv/](https://realpython.com/python-uv/)
