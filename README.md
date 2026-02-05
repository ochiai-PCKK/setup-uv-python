# setup-python-uv

最小構成で **uv（高速なPythonパッケージ／環境マネージャ）** を使い、ユーザ環境を汚さずに実行～再現性あるセットアップまでを行うサンプルです。Windows/PowerShell 前提。

---

## そもそもuvって何？
uvとは高速パッケージ＆プロジェクト管理ツール、pipやvenv、poetryなどの機能を統合した次世代ツールです。<br>
依存関係解決やインストールが従来より10〜100倍速く、仮想環境管理やPythonバージョン管理も一括で行えます。<br>
uvについてはかなり話題になってきているので、紹介記事などを参考にすることをおすすめいたします。<br>
本プロジェクトでも、取り扱っているため詳しくは[こちら](docs\03_uv_overview.md)をご確認ください。<br>
また、uvの基本的な使い方については[こちら](docs\02_basic_description.md)

## チェックリスト（このREADMEは次の観点をカバー）

* プロジェクトの概要説明
* セットアップ手順（初回～2回目以降）
* コマンド・uvの基本的な使い方
* **依存管理の2パターン（`uv add` / `uv pip install`）**
* 重要なファイルやディレクトリ構成
* uv設定場所（本プロジェクトが使う保管場所）の記載

---

## 1. プロジェクト概要

* 目的：`run.cmd` だけで **初回は環境構築 → 以後は即起動** する“セルフヒーリング型”ランチャを提供。
* 特長：

  * uv を **リポジトリ内（.uvbin）に無管理インストール**（PATHやユーザ環境を恒久変更しない）
  * Python 本体の取得、仮想環境（.venv）作成、依存導入、起動まで一気通貫
  * ZIP配布後のMOTW（ZoneId）による警告抑制を自動実施

---

## 2. セットアップ手順（Quick Start）

1. ZIPまたはクローンを取得
2. PowerShellで `run.cmd` を実行

   * 初回：uvダウンロード→Python取得→`.venv`作成→依存導入→アプリ起動
   * 2回目以降：既存環境をそのまま使用して即起動

> **依存導入の方針**
>
> * **簡易運用**：`uv pip install -r requirements.txt`
>   → requirements.txt に基づいてその場で導入
>
> * **再現性重視**：`uv pip compile` でロック（完全版requirements）を生成 → `uv pip sync requirements.txt` で一致させる
>
> * **pyproject.toml管理型**：`uv add requests` のように直接ライブラリを追加
>   → `pyproject.toml` と `uv.lock` に記録され、以降は `uv sync` で再現可能

---

## 3. コマンド・uvの基本

### 3.1 よく使う操作

```powershell
# Python本体（必要なら自動で入るが、明示導入も可）
uv python install 3.12
uv python list
uv python pin 3.12.11    # このプロジェクトで使う版をパッチまで固定

# venv
uv venv                   # 既定は .venv
uv venv --python 3.12
# ※ uvは基本「アクティベート不要」。必要なときだけ
. .\.venv\Scripts\Activate.ps1

# 依存（3種類の流儀から選ぶ）
uv pip install -r requirements.txt      # 追加中心／簡単
uv pip compile requirements.in -o requirements.txt
uv pip sync requirements.txt            # ロックに完全一致
uv add requests                         # toml+lockに追加し再現性確保
```

### 3.2 ツール系

```powershell
# 一時的にツールを実行（pipxのように）
uvx ruff@latest --version

# ツールをユーザ環境に常駐（PATH追加が必要）
uv tool install ruff
uv tool update-shell  # PATHの警告が出る場合に設定
```

> **アクティベートが不要な理由**：`uv run` / `uv pip ...` / `uv add ...` はカレント直下の `.venv` を自動認識して使用します。

---

## 4. 重要ファイル／ディレクトリ構成

```
repo-root/
├─ run.cmd                        # 入口（PowerShellへブリッジ）
├─ build_scripts/
│  └─ run.ps1                    # 初回セットアップ～起動まで一体実行
├─ requirements.txt              # 依存定義（ロック運用時は完全版requirements）
├─ pyproject.toml                # uv add を使う場合はこちらに依存を記録
├─ src/
│  └─ __main__.py                # アプリのエントリ
├─ .uvbin/                       # （初回実行時に作成）uv本体の無管理インストール先
└─ .venv/                        # （初回実行時に作成）仮想環境
```

---

## 5. 共有するファイル（run）について

* **利用者は `run.cmd` のみ**知っていればOK（初回セットアップ～起動まで自動）。
* 運用ポリシーは以下のどちらかをチームで決める：

  * `requirements.txt` ベースで install/sync
  * `pyproject.toml` ベースで add/sync

---

## 6. uvの設定・保管場所（本プロジェクトでの前提）

* **uv本体**：リポジトリ直下の **`.uvbin/uv.exe`** に無管理インストール（`UV_UNMANAGED_INSTALL`）。
* **Python本体**（uv管理）：`%APPDATA%\uv\python\cpython-<version>-windows-x86_64-none`
* **キャッシュ**：`%LOCALAPPDATA%\uv\cache`
* **仮想環境**：リポジトリ直下の `.venv/`
* **Pythonバージョン固定**：プロジェクトルートの `.python-version`（`uv python pin` で作成）

---

## 7. トラブルシューティング（簡易）

* **`ImportError: numpy が無い`**：ロックを使うなら `sync`、ロック無しなら `install`。
* **`uv: not recognized`**：`.uvbin\uv.exe` を直接呼ぶ／`$env:Path` に一時追加。
* **依存がtomlに反映されない**：`uv add` を使わず `uv pip install` した可能性あり。

---

## 8. ライセンス／注意

* 本リポジトリはサンプルです。実運用ではセキュリティポリシーや社内レジストリ設定も検討してください。

Yutaのプロジェクトだとどっち寄りの運用にしたい？
