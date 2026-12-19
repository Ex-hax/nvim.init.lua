# ==============================================
# nvim-docker launcher for Windows (PowerShell / Windows Terminal)
#   .\nvim.ps1                 open Neovim in /home/work
#   .\nvim.ps1 some/file.sql   arguments are passed to nvim (paths inside the container)
#
# Starts Docker Desktop and the "nvim" container if needed.
# The container is created by:  docker compose -f docker-compose.windows.yml up -d --build
# ==============================================

$ContainerName = "nvim"

function Write-Err($msg)  { Write-Host "[ERROR] $msg" -ForegroundColor Red }
function Write-Warn($msg) { Write-Host "[WARNING] $msg" -ForegroundColor Yellow }

function Test-Docker {
    docker info *> $null
    return ($LASTEXITCODE -eq 0)
}

# Docker running?
if (-not (Test-Docker)) {
    $desktop = Join-Path $env:ProgramFiles "Docker\Docker\Docker Desktop.exe"
    if (-not (Test-Path $desktop)) {
        Write-Err "Docker is not running and Docker Desktop was not found."
        exit 1
    }
    Write-Warn "Docker is not running, starting Docker Desktop..."
    Start-Process $desktop
    $ready = $false
    for ($i = 0; $i -lt 60; $i++) {
        Start-Sleep -Seconds 2
        if (Test-Docker) { $ready = $true; break }
    }
    if (-not $ready) {
        Write-Err "Docker Desktop did not start within 2 minutes."
        exit 1
    }
}

# Container exists?
docker container inspect $ContainerName *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Err "Container '$ContainerName' does not exist. Create it with:"
    Write-Host "  docker compose -f docker-compose.windows.yml up -d --build"
    exit 1
}

# Container running?
$status = docker container inspect -f '{{.State.Status}}' $ContainerName
if ($status -ne "running") {
    Write-Warn "Container '$ContainerName' is $status, starting..."
    docker start $ContainerName *> $null
    if ($LASTEXITCODE -ne 0) {
        Write-Err "Failed to start container '$ContainerName'."
        exit 1
    }
    Start-Sleep -Seconds 1
}

# Windows Terminal supports true colour; it doesn't set COLORTERM itself
$colorterm = if ($env:COLORTERM) { $env:COLORTERM } else { "truecolor" }

docker exec -it `
    -e TERM=xterm-256color `
    -e COLORTERM=$colorterm `
    $ContainerName nvim @args
exit $LASTEXITCODE
