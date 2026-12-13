#!/usr/bin/env bash
# =============================================================================
# mfmx-project-conventions — Repository integrity test (scripts/check.sh)
#
# PURPOSE : Verifies that templates, links, Makefile, install flow, versioned
#           Git hooks, feature index, .gitattributes, template notes, SKILL.md,
#           history hygiene, and annotated tags stay consistent and working.
# USAGE   : bash scripts/check.sh      (exit code 0 = all checks pass)
#           Runs in GitHub Actions on every PR and push to main.
# SAFE    : Never mutates the repo; runs all tests inside a temp directory
#           cleaned up on exit.
# REQUIRES: bash, git, GNU make, python3 + PyYAML (python3-yaml).
#
# Note: This script is this repo's own test suite; do not copy it as a template.
# =============================================================================
set -u
export LC_ALL=C

REPO="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cd "$REPO" || exit 1

pass=0; fail=0
ok(){ printf '  PASS  %s\n' "$1"; pass=$((pass+1)); }
ko(){ printf '  FAIL  %s\n' "$1"; fail=$((fail+1)); }

# Temporary Git identity for isolated test commits in CI.
GITC=(git -c user.name=check -c user.email=check@example.invalid -c commit.gpgsign=false)

echo "== 1. Links (excluding code blocks)"
if python3 - <<'PY'
import glob, os, re, sys
bad = []
for f in glob.glob('**/*.md', recursive=True):
    t = open(f, encoding='utf-8').read()
    t = re.sub(r'```.*?```', '', t, flags=re.S)
    t = re.sub(r'``.*?``|`[^`]*`', '', t)
    for m in re.finditer(r'\]\((\.{1,2}/[^)#\s]+)', t):
        if not os.path.exists(os.path.normpath(os.path.join(os.path.dirname(f), m.group(1)))):
            bad.append((f, m.group(1)))
for b in bad:
    print('        broken:', b[0], '->', b[1])
sys.exit(1 if bad else 0)
PY
then ok "no broken relative links"; else ko "broken relative links found"; fi

echo "== 2. Makefile and YAML"
if timeout 20 make >/dev/null 2>&1; then ok "make (help menu)"; else ko "make"; fi
if python3 -c "import yaml; yaml.safe_load(open('config.example.yaml'))" 2>/dev/null; then ok "config.example.yaml valid YAML"; else ko "config.example.yaml invalid or PyYAML missing"; fi
if grep -qE '^ +[^ ]' Makefile; then ko "Makefile has space-indented line (recipes must use TAB)"; else ok "Makefile has no space-indented lines"; fi

echo "== 3. make install (in temporary copies)"
T="$TMP/full"; mkdir -p "$T"
git ls-files -z | xargs -0 -I{} cp --parents {} "$T"/
if ( cd "$T" && timeout 20 make install >/dev/null 2>&1 ) && [ -f "$T/config.yaml" ] && [ -f "$T/.env" ] && [ -f "$T/docs/NOTES.local.md" ]; then
    ok "full copy: config.yaml, .env, docs/NOTES.local.md created"
else
    ko "full copy: make install did not create expected files"
fi
if ( cd "$T" && git init -q && git add -A && git diff --cached --name-only | grep -qE '(^|/)(\.env|config\.yaml|NOTES\.local\.md)$' ); then
    ko "a local/secret file entered git staging (.gitignore issue)"
else
    ok "local files (.env, config.yaml, NOTES.local.md) stay ignored"
fi
echo "REAL" > "$T/config.yaml"; echo "SECRET=1" > "$T/.env"
( cd "$T" && timeout 20 make install >/dev/null 2>&1 )
if [ "$(cat "$T/config.yaml")" = "REAL" ] && [ "$(cat "$T/.env")" = "SECRET=1" ]; then ok "existing local files were not overwritten"; else ko "make install overwrote existing local files"; fi
T="$TMP/makefile-only"; mkdir -p "$T"; cp Makefile "$T"/
if ( cd "$T" && timeout 20 make install >/dev/null 2>&1 ); then ok "standalone Makefile install succeeds"; else ko "standalone Makefile install failed"; fi

echo "== 4. Pre-commit hook (.githooks/pre-commit)"
H="$REPO/.githooks/pre-commit"
if [ -x "$H" ] && bash -n "$H"; then ok "pre-commit executable with valid syntax"; else ko "pre-commit not executable or invalid syntax"; fi
T="$TMP/hook"; mkdir -p "$T"
(
  cd "$T" && git init -q && cp -r "$REPO/.githooks" . && cp "$REPO/.gitignore" . && cp "$REPO/Makefile" .
  timeout 20 make install >/dev/null 2>&1
  [ "$(git config --get core.hooksPath)" = ".githooks" ] && echo P0 || echo F0
  C(){ "${GITC[@]}" commit -qm "$1" >/dev/null 2>&1; }
  cp -r "$REPO/docs" . && git add . && { C a && echo P1 || echo F1; }
  echo x > docs/NOTES.local.md; git add -f docs/NOTES.local.md; { C b && echo F2 || echo P2; }; git reset -q
  # Assemble fake secret at runtime so this test script itself does not trigger secret scanners.
  printf '%s = "%s"\n' "API_""KEY" "sk_live_""abcdefghijklmnop1234" > a.py; git add a.py; { C c && echo F3 || echo P3; }; git reset -q; rm -f a.py
  echo x > docs/features/example.local.md; git add -f docs/features/example.local.md; { C d && echo F4 || echo P4; }
) > "$TMP/hook.out" 2>&1
if grep -q P0 "$TMP/hook.out"; then ok "make install sets core.hooksPath=.githooks"; else ko "make install did not set core.hooksPath"; fi
if grep -q P1 "$TMP/hook.out"; then ok "repo docs can be committed"; else ko "repo docs blocked by hook"; fi
if grep -q P2 "$TMP/hook.out"; then ok "forced docs/NOTES.local.md blocked"; else ko "docs/NOTES.local.md was not blocked"; fi
if grep -q P3 "$TMP/hook.out"; then ok "staged secret blocked"; else ko "staged secret was not blocked"; fi
if grep -q P4 "$TMP/hook.out"; then ok "forced docs/features/*.local.md blocked"; else ko "docs/features/*.local.md was not blocked"; fi

echo "== 5. Pre-push hook (.githooks/pre-push)"
P="$REPO/.githooks/pre-push"
if [ -x "$P" ] && bash -n "$P"; then ok "pre-push executable with valid syntax"; else ko "pre-push not executable or invalid syntax"; fi
Z=0000000000000000000000000000000000000000
if ( cd "$TMP" && echo "refs/heads/f a refs/heads/main $Z" | bash "$P" >/dev/null 2>&1 ); then ok "solo main push allowed"; else ko "solo main push blocked"; fi
if ( cd "$TMP" && echo "refs/heads/f a refs/heads/main $Z" | PROTECTED_BRANCHES=main bash "$P" >/dev/null 2>&1 ); then ko "protected branch push was not blocked"; else ok "protected branch push blocked"; fi

echo "== 6. Feature index (docs/features/README.md)"
# Every feature doc (except README, _TEMPLATE, and *.local.md) must have a linked row in the index.
features_unlisted(){
    local d="$1" f n out=""
    [ -f "$d/README.md" ] || { echo "README.md-missing"; return; }
    for f in "$d"/*.md; do
        n="$(basename "$f")"
        case "$n" in README.md|_TEMPLATE.md|*.local.md) continue;; esac
        grep -qE "^\|[^|]*\]\(\./$n\)" "$d/README.md" || out="$out $n"
    done
    printf '%s' "$out"
}
u="$(features_unlisted docs/features)"
if [ -z "$u" ]; then ok "every feature doc is indexed"; else ko "unlisted feature docs:$u"; fi
T="$TMP/features"; mkdir -p "$T"; cp docs/features/README.md "$T"/; echo "# x" > "$T/unlisted-feature.md"
if [ -n "$(features_unlisted "$T")" ]; then ok "index check catches unlisted feature"; else ko "index check missed unlisted feature"; fi
echo '| [Unlisted](./unlisted-feature.md) | Sample | Active | No |' >> "$T/README.md"
if [ -z "$(features_unlisted "$T")" ]; then ok "indexed feature doc accepted"; else ko "indexed feature doc rejected"; fi
if git check-ignore -q docs/features/example.local.md && ! git check-ignore -q docs/features/example.md; then ok ".gitignore: feature .local.md ignored, .md tracked"; else ko ".gitignore handles feature files incorrectly"; fi

echo "== 7. Template note, SKILL.md, .gitattributes, history, tags"
miss=""
for f in CHANGELOG.md config.example.yaml .env.example .gitignore .gitattributes .githooks/pre-commit .githooks/pre-push justfile Makefile docs/*.md docs/ASKED/_TEMPLATE.md docs/features/README.md docs/features/_TEMPLATE.md docs/standards/*.md; do
    case "$f" in *.local.md) continue;; esac
    grep -q 'Template: https' "$f" || miss="$miss $f"
done
if [ -z "$miss" ]; then ok "template note present in all templates"; else ko "missing template note:$miss"; fi
if grep -q '^name: mfmx-project-conventions$' SKILL.md && grep -q '^description:' SKILL.md; then
    ok "SKILL.md frontmatter valid"
else
    ko "SKILL.md frontmatter invalid"
fi
if git check-attr merge -- docs/TODO.DONE.md | grep -q 'merge: union' && git check-attr eol -- Makefile | grep -q 'eol: lf' && git check-attr eol -- justfile | grep -q 'eol: lf'; then
    ok ".gitattributes active (merge=union, Makefile/justfile eol=lf)"
else
    ko ".gitattributes did not match expected output"
fi
leak="$(git log --all --name-only --format= | grep -E '\.local(\.|$)' | grep -v '\.example\.' || true)"
if [ -z "$leak" ]; then ok "no private (*.local) files in git history"; else ko "private file in git history: $leak"; fi
light=""
for t in $(git tag); do [ "$(git cat-file -t "$t")" = tag ] || light="$light $t"; done
if [ -z "$light" ]; then ok "all tags are annotated"; else ko "lightweight tags:$light"; fi

echo "== 8. Skill helper scripts (scripts/*.sh)"
for s in scripts/install-skill.sh scripts/check-update.sh; do
    if [ -x "$s" ] && bash -n "$s"; then ok "$s executable and valid syntax"; else ko "$s not executable or invalid syntax"; fi
    if command -v shellcheck >/dev/null 2>&1; then
        if shellcheck -S warning "$s"; then ok "$s shellcheck"; else ko "$s shellcheck"; fi
    fi
done
T="$TMP/skill-home"; mkdir -p "$T/.claude/skills"
if HOME="$T" bash scripts/install-skill.sh --dry-run >/dev/null 2>&1; then ok "install-skill --dry-run (isolated HOME)"; else ko "install-skill --dry-run failed"; fi
if [ -e "$T/.claude/skills/mfmx-project-conventions" ]; then ko "install-skill changed files during --dry-run"; else ok "install-skill --dry-run changed nothing"; fi
if MFMX_SKILL_DIR="$TMP/not-a-clone" bash scripts/check-update.sh >/dev/null 2>&1; then ok "check-update on a non-git dir exits cleanly"; else ko "check-update on a non-git dir did not exit cleanly"; fi

echo "== RESULT: $pass PASS, $fail FAIL"
[ "$fail" -eq 0 ]
