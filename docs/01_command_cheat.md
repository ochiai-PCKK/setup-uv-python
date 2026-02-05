# uvのコマンドチートシート


## 0. Python 本体まわり
```powershell
# 使える Python を入れる／一覧する／消す
uv python install 3.12
uv python list
uv python uninstall 3.12

# プロジェクトで使うバージョンを固定（.python-version を作成）
uv python pin 3.12   # ディレクトリ単位で効く
```
uv は 必要なら自動で Python を落として使うので、事前に入れてなくてもOKです。pin を使うと、そのディレクトリでは指定の Python が使われます。

## 1. 仮想環境作成（venv）
```powershell
# .venv を作る（なければ Python も自動取得）
uv venv             # 既定で .venv
uv venv --python 3.12

# アクティベート（必要なときだけ）
.\.venv\Scripts\Activate.ps1   # PowerShell
# 解除
deactivate
```

## 2. パッケージ管理（pip 互換）
```powershell
# 入れる／バージョン指定／複数
uv pip install pandas
uv pip install "ruff==0.5.0"
uv pip install pandas ruff

# requirements.txt から
uv pip install -r requirements.txt

# アンインストール／一覧／固定書き出し／情報／整合性チェック
uv pip uninstall ruff
uv pip list
uv pip freeze
uv pip show pandas
uv pip check
```

