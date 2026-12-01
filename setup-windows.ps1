param([switch]$WithModel, [string]$Python = 'python')
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not [Environment]::Is64BitProcess) { throw 'Use 64-bit PowerShell.' }
& $Python -c "import sys; assert sys.version_info[:2] == (3,12), 'Python 3.12 is required'; assert sys.maxsize > 2**32, '64-bit Python is required'"
if ($LASTEXITCODE -ne 0) { throw 'Select Python 3.12 with -Python <python.exe>.' }
$venvPython = Join-Path $PSScriptRoot '.venv/Scripts/python.exe'
if (-not (Test-Path -LiteralPath $venvPython)) {
    & $Python -m venv (Join-Path $PSScriptRoot '.venv')
    if ($LASTEXITCODE -ne 0) { throw 'Failed to create .venv.' }
}
& $venvPython -c "import sys; assert sys.version_info[:2] == (3,12) and sys.maxsize > 2**32, 'Existing .venv must use Python 3.12 x64; rename it before setup'"
if ($LASTEXITCODE -ne 0) { throw 'Existing .venv is incompatible. Rename it to preserve it, then rerun setup.' }
& $venvPython -m pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) { throw 'Website dependency installation failed.' }
if ($WithModel) {
    & $venvPython -m pip install torch==2.11.0 --index-url https://download.pytorch.org/whl/cu128
    if ($LASTEXITCODE -ne 0) { throw 'CUDA PyTorch installation failed.' }
    & $venvPython -m pip install -r requirements-model.txt huggingface_hub
    if ($LASTEXITCODE -ne 0) { throw 'Model dependency installation failed.' }
    & $venvPython -c "import torch; assert torch.cuda.is_available(), 'CUDA unavailable: check NVIDIA driver'; print(torch.cuda.get_device_name(0))"
    if ($LASTEXITCODE -ne 0) { throw 'Model requires a supported NVIDIA GPU and driver.' }
}
& $venvPython manage.py migrate --noinput
if ($LASTEXITCODE -ne 0) { throw 'Database migration failed.' }
& $venvPython manage.py seed_cpe49
if ($LASTEXITCODE -ne 0) { throw 'Problem import failed.' }
Write-Host 'Setup complete. Create your own login:'
Write-Host '.\.venv\Scripts\python.exe manage.py createsuperuser'
Write-Host 'Demo website: .\start-windows.ps1 -Demo'
Write-Host 'Live website: .\start-windows.ps1'
