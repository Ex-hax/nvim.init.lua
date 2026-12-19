# Running on a Windows PC (Docker Desktop)

The Mac setup (`Dockerfile`, `docker-compose.yml`, `nvim.sh`) targets Apple Silicon behind
the company VPN. On a Windows PC use these files instead:

| File | Purpose |
|---|---|
| `Dockerfile.windows` | x86_64 image: same tools, no corporate CA, zsh installed |
| `Dockerfile.windows.dockerignore` | keeps `certs/` / `corp-ca.crt` and other keys out of the Windows build |
| `docker-compose.windows.yml` | builds/runs the `nvim` container, mounts your project folder |
| `nvim.ps1` | launcher: starts Docker Desktop + the container, opens Neovim |

## Requirements
- Docker Desktop with the WSL 2 backend (Linux containers)
- Windows Terminal, with a [Nerd Font](https://www.nerdfonts.com/) selected for the icons

## 1. Build and start (once, and after changing `src/`)
```powershell
cd D:\Personal\nvim.init.lua
docker compose -f docker-compose.windows.yml up -d --build
```
Plain `docker compose up -d` uses the **Mac** files and fails with
`"/certs/corp-ca.crt": not found`. To make the plain command use the Windows files on
this PC, put this in a `.env` file in the repo folder (git-ignored):
```
COMPOSE_FILE=docker-compose.windows.yml
```

## 2. Open Neovim
```powershell
.\nvim.ps1
```
If PowerShell blocks the script, allow local scripts once:
`Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

The first start installs the plugins, Mason language servers and Treesitter parsers (takes a minute).
They're kept in the `nvim_data` volume. Claude Code's login is kept in `claude_config`.

## Project folder
By default `%USERPROFILE%\work` is mounted at `/home/work`. To use another folder, create a
`.env` file next to `docker-compose.windows.yml` (it's git-ignored):
```
NVIM_WORK_DIR=D:/Projects
```
then run `docker compose -f docker-compose.windows.yml up -d` again.

## Dev mode (edit `src/` without rebuilding)
```powershell
docker compose -f docker-compose.windows.yml -f docker-compose.dev.yml up -d
```
Back to normal: `docker compose -f docker-compose.windows.yml up -d --build`

## Notes
- Don't run `docker compose down -v`: `-v` deletes the plugin and Claude volumes.
- Files changed from Windows (not from inside the container) may not refresh in the file tree
  automatically, because file-change events don't cross from Windows into the container.
  Press `R` in the tree to refresh.
- Projects under a WSL path (`\\wsl$\...`) are much faster than ones on `C:` / `D:`.
