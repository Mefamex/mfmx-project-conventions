# =============================================================================
# [Project Name] — Makefile (Unix Task Runner)
#
# Self-documenting task runner. Running plain `make` prints an aligned help menu.
#
# MANDATORY LIFECYCLE TARGETS (same 6 targets as justfile):
# [install, reinstall, update, run, clean, remove]
#
# NOTES FOR ADOPTERS:
# 1. Pick ONE runner per project (`justfile` for cross-platform/Windows, `Makefile`
#    for Unix, or your stack's native runner). Do not maintain duplicates.
# 2. This is a template: empty targets only echo messages and exit 0. Running
#    `make verify` on an unfilled template is NOT evidence.
# 3. Replace every `# [...]` line with your stack's real command and delete the
#    placeholder comment.
# 4. If a mandatory target does not apply, keep it with `@echo "Not applicable"`.
# 5. Recipe lines MUST be indented with a TAB character (never spaces).
#
# Template: https://github.com/Mefamex/mfmx-project-conventions — latest version and other templates live there.
# =============================================================================

.DEFAULT_GOAL := help
.PHONY: help install reinstall update run dev lint test verify build clean remove skill-install skill-check-update

help: ## List available commands and descriptions
	@echo "Usage: make [target]"
	@echo ""
	@echo "Available targets:"
	@LC_ALL=C grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

# --- 1. SETUP & LIFECYCLE (Mandatory Targets) ---

install: ## Install dependencies, copy local templates, and enable Git hooks
	@test -f config.yaml || ! test -f config.example.yaml || { cp config.example.yaml config.yaml && echo "==> Created config.yaml from config.example.yaml."; }
	@test -f .env || ! test -f .env.example || { cp .env.example .env && echo "==> Created .env from .env.example; write real values only in .env."; }
	@test -f docs/NOTES.local.md || ! test -f docs/NOTES.local.example.md || { cp docs/NOTES.local.example.md docs/NOTES.local.md && echo "==> Created docs/NOTES.local.md (private, gitignored)."; }
	@test ! -d .githooks || ! test -d .git || { git config core.hooksPath .githooks && echo "==> Enabled Git hooks (core.hooksPath = .githooks)."; }
	@echo "==> Installing dependencies..."
	# [Add install command: uv sync / pnpm install / go mod download]

reinstall: remove install ## Remove environment and perform a clean reinstall
	@echo "==> Clean reinstall complete."

skill-install: ## Install this repo as a global agent skill and link existing agent folders
	@bash scripts/install-skill.sh

skill-check-update: ## Check for a newer skill release (read-only; never pulls)
	@bash scripts/check-update.sh

update: ## Update dependencies to latest compatible versions
	@echo "==> Updating dependencies..."
	# [Add update command: uv lock --upgrade / pnpm update / go get -u ./...]

remove: ## Remove installed dependencies, virtual environments, and build outputs
	@echo "==> Removing environment and build artifacts..."
	rm -rf node_modules .venv venv dist build
	@echo "Removal complete."

# --- 2. RUN & DEVELOP ---

run: ## Run the application / main entrypoint
	@echo "==> Running application..."
	# [Add run command: uv run python main.py / node index.js / go run .]

dev: ## Start local development server / watch mode
	@echo "==> Starting dev mode..."
	# [Add dev command]

# --- 3. VERIFICATION ---

lint: ## Run linters, format checks, and static type checks
	@echo "==> Running static analysis..."
	# [Add lint command: ruff check . / pnpm run lint / cargo clippy]

test: ## Run unit and integration tests
	@echo "==> Running tests..."
	# [Add test command: pytest -v / pnpm test / go test ./...]

verify: lint test ## Run full verification chain before commit/push (lint + test)
	@echo "==> All checks passed (ALL_OK)."

# --- 4. BUILD & CLEAN ---

build: ## Build production artifacts (dist / build / binary)
	@echo "==> Building artifacts..."
	# [Add build command: pnpm run build / uv build / go build]

clean: ## Clean temporary files, build artifacts, and caches
	@echo "==> Cleaning temporary files..."
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	rm -rf dist build .pytest_cache .ruff_cache logs/*.log
	@echo "Clean complete."
