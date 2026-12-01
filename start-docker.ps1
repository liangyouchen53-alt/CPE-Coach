param([switch]$Build, [int]$WaitSeconds = 90)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$python = Join-Path $PSScriptRoot '.venv/Scripts/python.exe'
if ($env:CPE_PYTHON) { $python = $env:CPE_PYTHON }
if (-not (Test-Path -LiteralPath $python)) { $python = 'python' }
$docker = & $python -c "from coach.judging import find_docker; print(find_docker() or '')"
if ($LASTEXITCODE -ne 0 -or -not $docker) { throw 'Docker CLI not found. Install Docker Desktop AMD64, or set DOCKER_EXE.' }
function Get-DockerKind {
    # Windows PowerShell 5.1 converts redirected native stderr to error records.
    $ErrorActionPreference = 'Continue'
    $value = & $docker info --format '{{.OSType}}' 2>$null
    if ($LASTEXITCODE -eq 0) { return $value }
    return $null
}
$kind = Get-DockerKind
if (-not $kind) {
    $desktop = @(
        (Join-Path $env:ProgramFiles 'Docker/Docker/Docker Desktop.exe'),
        (Join-Path $env:LOCALAPPDATA 'Programs/DockerDesktop/Docker Desktop.exe')
    ) | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    if (-not $desktop) { throw 'Docker Desktop not found. Start it manually, then rerun.' }
    Start-Process -FilePath $desktop -WindowStyle Hidden
    $deadline = (Get-Date).AddSeconds($WaitSeconds)
    do {
        Write-Host 'Waiting for Docker Desktop...'
        Start-Sleep -Seconds 3
        $kind = Get-DockerKind
        if ($kind) { break }
    } while ((Get-Date) -lt $deadline)
    if (-not $kind) { throw 'Docker is not ready. Complete first-run setup in Docker Desktop, then rerun.' }
}
if ($kind -ne 'linux') { throw 'Switch Docker Desktop to Linux containers.' }
if ($Build) {
    & $docker build -t cpe-judge:local ./judge
    if ($LASTEXITCODE -ne 0) { throw 'Judge image build failed.' }
}
& $docker image inspect cpe-judge:local --format '{{.Id}}'
if ($LASTEXITCODE -ne 0) { throw 'Judge image missing. Run .\start-docker.ps1 -Build.' }
Write-Host 'Docker and cpe-judge:local are ready.'
