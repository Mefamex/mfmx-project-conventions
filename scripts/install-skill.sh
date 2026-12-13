#!/usr/bin/env bash
# =============================================================================
# mfmx-project-conventions - install this repository as a global agent skill
#
# USAGE   : scripts/install-skill.sh [--dry-run]
# DEFAULT : clones into ~/.agents/skills/mfmx-project-conventions and links
#           only the agent skill folders that already exist.
# SAFE    : never overwrites an existing clone, plain copy, or foreign symlink.
# ENV     : MFMX_SKILL_DIR, MFMX_SKILL_REPO
# =============================================================================
set -euo pipefail

REPO_URL="${MFMX_SKILL_REPO:-https://github.com/Mefamex/mfmx-project-conventions.git}"
TARGET="${MFMX_SKILL_DIR:-$HOME/.agents/skills/mfmx-project-conventions}"
DRY_RUN=0

for arg in "$@"; do
	case "$arg" in
	--dry-run | -n) DRY_RUN=1 ;;
	-h | --help)
		sed -n '2,10p' "$0"
		exit 0
		;;
	*)
		echo "Unknown option: $arg" >&2
		exit 2
		;;
	esac
done

run() {
	if [ "$DRY_RUN" -eq 1 ]; then
		printf '[dry-run] %s\n' "$*"
	else
		"$@"
	fi
}

resolve_dir() {
	(cd "$1" 2>/dev/null && pwd -P) || true
}

AGENT_DIRS=(
	"$HOME/.claude/skills"
	"$HOME/.gemini/config/skills"
	"$HOME/.codex/skills"
	"$HOME/.copilot/skills"
	"$HOME/.cline/skills"
	"$HOME/.pi/agent/skills"
	"$HOME/.qwen/skills"
	"$HOME/.config/opencode/skills"
)

echo "==> Skill target: $TARGET"
echo "==> Repository : $REPO_URL"

if [ -L "$TARGET" ] && [ ! -e "$TARGET" ]; then
	echo "ERROR: $TARGET is a broken symlink. Remove it first." >&2
	exit 1
fi

if [ -d "$TARGET" ]; then
	if [ -d "$TARGET/.git" ]; then
		if [ -n "$(git -C "$TARGET" --no-optional-locks status --porcelain)" ]; then
			echo "ERROR: existing clone has uncommitted changes: $TARGET" >&2
			echo "       Commit or stash them (or move the folder away) and re-run." >&2
			exit 1
		fi
		echo "==> Existing clean clone found; skipping clone."
	else
		echo "ERROR: $TARGET exists but is not a Git clone (plain copy?)." >&2
		echo "       Move it away first, then re-run. Nothing was changed." >&2
		exit 1
	fi
elif [ -e "$TARGET" ]; then
	echo "ERROR: $TARGET exists and is not a directory. Nothing was changed." >&2
	exit 1
else
	run mkdir -p "$(dirname "$TARGET")"
	run git clone "$REPO_URL" "$TARGET"
fi

status=0
for dir in "${AGENT_DIRS[@]}"; do
	[ -d "$dir" ] || continue
	link="$dir/mfmx-project-conventions"

	if [ -L "$link" ]; then
		if [ -d "$TARGET" ] && [ "$(resolve_dir "$link")" = "$(resolve_dir "$TARGET")" ]; then
			echo "==> OK (already linked): $link"
		else
			echo "WARN: $link points elsewhere ($(readlink "$link")); leaving it." >&2
			status=1
		fi
	elif [ -e "$link" ]; then
		echo "WARN: $link exists and is not a symlink; leaving it." >&2
		status=1
	else
		run ln -s "$TARGET" "$link"
		[ "$DRY_RUN" -eq 1 ] || echo "==> Linked: $link"
	fi
done

if [ "$DRY_RUN" -eq 1 ]; then
	echo "==> Dry run complete; nothing was changed."
fi
exit "$status"
