param([switch]$Demo, [switch]$BaseModel)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$venvPython = Join-Path $PSScriptRoot '.venv/Scripts/python.exe'
if (-not $env:CPE_PYTHON -and (Test-Path -LiteralPath $venvPython)) { $env:CPE_PYTHON = $venvPython }
. (Join-Path $PSScriptRoot '啟動共用.ps1')
if ($Demo) {
    Assert-CpePortAvailable -Port 8000
    $python = Get-CpePython -Purpose Website
    $env:HINT_MODE = 'demo'
    Update-CpeDatabase -PythonExecutable $python
    & $python manage.py runserver 127.0.0.1:8000
} else {
    & (Join-Path $PSScriptRoot '啟動網站-真實模型.ps1') -BaseModel:$BaseModel
}
if ($LASTEXITCODE -ne 0) { throw 'Website stopped with an error.' }
