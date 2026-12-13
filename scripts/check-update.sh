#!/usr/bin/env bash
# =============================================================================
# mfmx-project-conventions - read-only update check
#
# USAGE   : scripts/check-update.sh
# SAFE    : read-only; never runs git pull or changes the working tree.
# ENV     : MFMX_SKILL_DIR, MFMX_UPDATE_TIMEOUT (seconds, default 20)
# =============================================================================
set -uo pipefail

TARGET="${MFMX_SKILL_DIR:-$HOME/.agents/skills/mfmx-project-conventions}"
TIMEOUT_SEC="${MFMX_UPDATE_TIMEOUT:-20}"
CHANGELOG_URL="https://github.com/Mefamex/mfmx-project-conventions/blob/main/CHANGELOG.md"

if [ ! -d "$TARGET/.git" ]; then
	echo "Not a Git clone: $TARGET"
	echo "Skipping update check (install with scripts/install-skill.sh first)."
	exit 0
fi

cd "$TARGET" || exit 0

branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo unknown)"
dirty="$(git --no-optional-locks status --porcelain 2>/dev/null | wc -l | tr -d ' ')"
local_desc="$(git describe --tags --dirty --always --match 'v*' 2>/dev/null || git rev-parse --short HEAD)"
local_tag="$(git describe --tags --abbrev=0 --match 'v*' 2>/dev/null || echo none)"

echo "==> mfmx-project-conventions"
echo "    Install : $TARGET"
echo "    Branch  : $branch"
echo "    Local   : $local_desc"
if [ "$dirty" -ne 0 ]; then
	echo "    WARNING : $dirty uncommitted change(s); git pull --ff-only will refuse."
fi

if ! git remote get-url origin >/dev/null 2>&1; then
	echo "    No 'origin' remote; skipping."
	exit 0
fi

remote_tags() {
	if command -v timeout >/dev/null 2>&1; then
		GIT_TERMINAL_PROMPT=0 timeout "$TIMEOUT_SEC" git ls-remote --tags --refs --sort=-v:refname origin 'v*'
	elif command -v gtimeout >/dev/null 2>&1; then
		GIT_TERMINAL_PROMPT=0 gtimeout "$TIMEOUT_SEC" git ls-remote --tags --refs --sort=-v:refname origin 'v*'
	else
		GIT_TERMINAL_PROMPT=0 git ls-remote --tags --refs --sort=-v:refname origin 'v*'
	fi
}

if ! remote="$(remote_tags 2>/dev/null)" || [ -z "$remote" ]; then
	echo "    Could not reach the remote (offline/timeout); skipping."
	exit 0
fi

latest="$(printf '%s\n' "$remote" | awk -F'\t' 'NR == 1 { sub("refs/tags/", "", $2); print $2 }')"

version_gt() { # exit 0 when $1 is newer than $2 (vMAJOR.MINOR.PATCH)
	awk -v a="${1#v}" -v b="${2#v}" 'BEGIN {
        n = split(a, A, "."); m = split(b, B, ".")
        for (i = 1; i <= n || i <= m; i++) {
            if ((A[i] + 0) > (B[i] + 0)) exit 0
            if ((A[i] + 0) < (B[i] + 0)) exit 1
        }
        exit 1
    }'
}

echo "    Remote  : $latest (latest tag)"

if [ "$latest" = "$local_tag" ] || ! version_gt "$latest" "$local_tag"; then
	echo "==> Up to date."
	exit 0
fi

echo
echo "==> UPDATE AVAILABLE: $local_tag -> $latest"
echo "    What changed : $CHANGELOG_URL"
echo "    Update       : git -C \"$TARGET\" pull --ff-only"
echo "    Note         : the loaded skill is not reloaded mid-session; start a new"
echo "                   agent session after updating."
