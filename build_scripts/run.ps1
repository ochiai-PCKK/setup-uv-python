[CmdletBinding()]
param(
  [string]$Python = '3.12',              # 使うPythonメジャー/マイナー
  [string]$Venv   = '.venv',             # venv 置き場
  [string]$Req    = 'requirements.txt',  # 依存リスト
  [switch]$ForceSync,                    # 依存を強制同期
  [switch]$RecreateVenv                  # venv を作り直し
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSCommandPath | Split-Path -Parent
Set-Location $root

# --- 0) ZIP配布後の警告対策（MOTW解除：失敗しても続行） ---
Get-ChildItem -Recurse -File -Force $root | Unblock-File -ErrorAction SilentlyContinue

# --- 1) uv のローカル導入（ユーザ環境を汚さない） ---
$uvDir = Join-Path $root '.uvbin'
$uvExe = Join-Path $uvDir 'uv.exe'
function Get-Uv {
  if (Test-Path $uvExe) { return $uvExe }
  New-Item -ItemType Directory -Path $uvDir -Force | Out-Null
  # 環境を汚さない「無管理インストール」先を指定
  $env:UV_UNMANAGED_INSTALL = $uvDir
  # 公式インストーラスクリプト実行
  Invoke-WebRequest https://astral.sh/uv/install.ps1 -UseBasicParsing | Invoke-Expression
  if (!(Test-Path $uvExe)) { throw "uv のインストールに失敗しました。" }
  return $uvExe
}
$uv = Get-Uv
Write-Host "uv: $(& $uv --version)"

# --- 2) Python 本体の確保 ---
& $uv python install $Python

# --- 3) venv の用意 ---
if ($RecreateVenv -and (Test-Path $Venv)) {
  Write-Host "Recreate venv: $Venv"
  Remove-Item $Venv -Recurse -Force
}
if (!(Test-Path (Join-Path $Venv 'Scripts\python.exe'))) {
  & $uv venv --python $Python $Venv
}

# --- 4) 依存の“同期”（ハッシュ比較で必要時のみ） ---
$reqPath = Join-Path $root $Req
$hashFile = Join-Path $Venv '.req.sha256'
function Get-FileHashHex($p) {
  if (!(Test-Path $p)) { return '' }
  (Get-FileHash -Algorithm SHA256 $p).Hash.ToLower()
}
$needSync = $ForceSync
if (Test-Path $reqPath) {
  $cur = Get-FileHashHex $reqPath
  if (Test-Path $hashFile) {
    $old = Get-Content $hashFile -ErrorAction SilentlyContinue
  } else {
    $old = ''
  }
  if ($cur -ne $old) { $needSync = $true }
  if ($needSync) {
    Write-Host "Sync dependencies from $Req"
    & $uv pip install -r $Req
    Set-Content -Path $hashFile -Value $cur -NoNewline
  }
} else {
  Write-Host "requirements.txt が無いため依存同期をスキップします。"
}

# --- 5) 実行（引数はそのまま転送） ---
Write-Host "Launching..."
& $uv run -m src.__main__ @args
