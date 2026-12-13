# =============================================================================
# [Project Name] — justfile (Cross-Platform Task Runner)
#
# Runs natively on Windows (no WSL required), macOS, and Linux: https://just.systems
# Running plain `just` lists all available recipes with descriptions.
#
# MANDATORY LIFECYCLE TARGETS (same 6 targets as Makefile):
# [install, reinstall, update, run, clean, remove]
#
# NOTES FOR ADOPTERS:
# 1. Pick ONE runner per project (`justfile`, `Makefile`, or your stack's native
#    runner). Do not maintain duplicates.
# 2. Running `just verify` on an unfilled template is NOT evidence; replace every
#    `# [...]` placeholder with your stack's real command.
#
# Template: https://github.com/Mefamex/mfmx-project-conventions — latest version and other templates live there.
# =============================================================================

set windows-shell := ["powershell.exe", "-NoLogo", "-Command"]

# List available commands and descriptions
default:
    @just --list

# --- 1. SETUP & LIFECYCLE (Mandatory Targets) ---

# Install dependencies, copy local templates, and enable Git hooks
[unix]
install:
    @test -f config.yaml || ! test -f config.example.yaml || { cp config.example.yaml config.yaml && echo "==> Created config.yaml."; }
    @test -f .env || ! test -f .env.example || { cp .env.example .env && echo "==> Created .env; write real values only in .env."; }
    @test -f docs/NOTES.local.md || ! test -f docs/NOTES.local.example.md || { cp docs/NOTES.local.example.md docs/NOTES.local.md && echo "==> Created docs/NOTES.local.md."; }
    @test ! -d .githooks || ! test -d .git || { git config core.hooksPath .githooks && echo "==> Enabled Git hooks (core.hooksPath = .githooks)."; }
    @echo "==> Installing dependencies..."
    # [Add install command: uv sync / pnpm install / go mod download]

[windows]
install:
    @if (!(Test-Path config.yaml) -and (Test-Path config.example.yaml)) { Copy-Item config.example.yaml config.yaml; Write-Host "==> Created config.yaml." }
    @if (!(Test-Path .env) -and (Test-Path .env.example)) { Copy-Item .env.example .env; Write-Host "==> Created .env; write real values only in .env." }
    @if (!(Test-Path docs/NOTES.local.md) -and (Test-Path docs/NOTES.local.example.md)) { Copy-Item docs/NOTES.local.example.md docs/NOTES.local.md; Write-Host "==> Created docs/NOTES.local.md." }
    @if ((Test-Path .githooks) -and (Test-Path .git)) { git config core.hooksPath .githooks; Write-Host "==> Enabled Git hooks (core.hooksPath = .githooks)." }
    @Write-Host "==> Installing dependencies..."
    # [Add install command: uv sync / pnpm install / go mod download]

# Install this repo as a global agent skill and link existing agent folders
[unix]
skill-install:
    @bash scripts/install-skill.sh

[windows]
skill-install:
    @powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/install-skill.ps1

# Check for a newer skill release (read-only; never pulls)
[unix]
skill-check-update:
    @bash scripts/check-update.sh

[windows]
skill-check-update:
    @powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/check-update.ps1

# Remove environment and perform a clean reinstall
reinstall: remove install
    @echo "==> Clean reinstall complete."

# Update dependencies to latest compatible versions
update:
    @echo "==> Updating dependencies..."
    # [Add update command: uv lock --upgrade / pnpm update / go get -u ./...]

# Remove installed dependencies, virtual environments, and build outputs
[unix]
remove:
    @echo "==> Removing environment and build artifacts..."
    rm -rf node_modules .venv venv dist build
    @echo "Removal complete."

[windows]
remove:
    @Write-Host "==> Removing environment and build artifacts..."
    @foreach ($p in @('node_modules','.venv','venv','dist','build')) { if (Test-Path $p) { Remove-Item -Recurse -Force $p } }
    @Write-Host "Removal complete."

# --- 2. RUN & DEVELOP ---

# Run the application / main entrypoint
run:
    @echo "==> Running application..."
    # [Add run command: uv run python main.py / node index.js / go run .]

# Start local development server / watch mode
dev:
    @echo "==> Starting dev mode..."
    # [Add dev command]

# --- 3. VERIFICATION ---

# Run linters, format checks, and static type checks
lint:
    @echo "==> Running static analysis..."
    # [Add lint command: ruff check . / pnpm run lint / cargo clippy]

# Run unit and integration tests
test:
    @echo "==> Running tests..."
    # [Add test command: pytest -v / pnpm test / go test ./...]

# Run full verification chain before commit/push (lint + test)
verify: lint test
    @echo "==> All checks passed (ALL_OK)."

# --- 4. BUILD & CLEAN ---

# Build production artifacts (dist / build / binary)
build:
    @echo "==> Building artifacts..."
    # [Add build command: pnpm run build / uv build / go build]

# Clean temporary files, build artifacts, and caches
[unix]
clean:
    @echo "==> Cleaning temporary files..."
    find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
    rm -rf dist build .pytest_cache .ruff_cache logs/*.log
    @echo "Clean complete."

[windows]
clean:
    @Write-Host "==> Cleaning temporary files..."
    @foreach ($p in @('dist','build','.pytest_cache','.ruff_cache')) { if (Test-Path $p) { Remove-Item -Recurse -Force $p } }
    @Write-Host "Clean complete."
