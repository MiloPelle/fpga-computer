#!/usr/bin/env bash
# remove-claude-attribution.sh
# Removes Claude attribution from every commit in this repo:
#   - "Co-Authored-By: Claude ..." lines
#   - "Claude-Session: ..." lines
#   - "Generated with [Claude Code]" lines
#   - commits *authored* as Claude (noreply@anthropic.com) are re-authored to you
#
# Run it from Git Bash inside the repo folder:
#   bash remove-claude-attribution.sh

set -e

# ---- checks ----
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "ERROR: run this inside your repo folder."
    exit 1
fi
cd "$(git rev-parse --show-toplevel)"

if [ -n "$(git status --porcelain)" ]; then
    echo "ERROR: you have uncommitted changes. Commit or stash them first, then run again."
    exit 1
fi

MY_NAME="$(git config user.name || true)"
MY_EMAIL="$(git config user.email || true)"
if [ -z "$MY_NAME" ] || [ -z "$MY_EMAIL" ]; then
    echo "ERROR: git user.name / user.email aren't set. Set them first:"
    echo '  git config user.name "Your Name"'
    echo '  git config user.email "you@example.com"'
    exit 1
fi

count_trailers() { git log --branches --tags -i --grep="Co-Authored-By: Claude" --grep="Claude-Session:" --grep="Generated with \[Claude Code\]" --format=%H | sort -u | wc -l | tr -d ' '; }
count_authored() { git log --branches --tags --format="%ae %ce" | grep -ci "noreply@anthropic.com" || true; }

T=$(count_trailers)
A=$(count_authored)
echo "Commits with Claude lines in the message: $T"
echo "Commits authored/committed as Claude:     $A"
if [ "$T" = "0" ] && [ "$A" = "0" ]; then
    echo "Nothing to remove. If GitHub still shows Claude, it's probably cached. Give it a day."
    exit 0
fi

# ---- warn about branches that only exist on GitHub ----
if git remote get-url origin >/dev/null 2>&1; then
    git fetch -q origin || true
    MISSING=""
    for rb in $(git for-each-ref --format="%(refname:strip=3)" refs/remotes/origin/); do
        [ "$rb" = "HEAD" ] && continue
        git show-ref --verify --quiet "refs/heads/$rb" || MISSING="$MISSING $rb"
    done
    if [ -n "$MISSING" ]; then
        echo "NOTE: these branches exist on GitHub but not locally:$MISSING"
        echo "      They won't be cleaned. To include them, run for each:  git checkout <branch>"
        echo "      then run this script again (or delete them on GitHub if you don't need them)."
        echo
    fi
fi

# ---- backup ----
REPO_NAME="$(basename "$PWD")"
BACKUP="../${REPO_NAME}-backup-$(date +%Y%m%d-%H%M%S).bundle"
git bundle create "$BACKUP" --all >/dev/null 2>&1
echo "Backup saved to: $BACKUP"
echo "(Restore with: git clone \"$BACKUP\" restored-repo)"
echo

read -r -p "Rewrite history now? This changes every commit's ID. (y/n) " ANS
[ "$ANS" = "y" ] || { echo "Cancelled. Nothing changed."; exit 0; }

# ---- rewrite ----
export FILTER_BRANCH_SQUELCH_WARNING=1
export MY_NAME MY_EMAIL

git filter-branch -f \
  --msg-filter '
    sed -e "/^[[:space:]]*Co-Authored-By:[[:space:]]*Claude/Id" \
        -e "/^[[:space:]]*Claude-Session:/d" \
        -e "/Generated with \[Claude Code\]/d" |
    awk "NF{for(i=0;i<blank;i++)print \"\"; blank=0; print; next} {blank++}"
  ' \
  --env-filter '
    if echo "$GIT_AUTHOR_EMAIL" | grep -qi "noreply@anthropic.com"; then
        export GIT_AUTHOR_NAME="$MY_NAME"
        export GIT_AUTHOR_EMAIL="$MY_EMAIL"
    fi
    if echo "$GIT_COMMITTER_EMAIL" | grep -qi "noreply@anthropic.com"; then
        export GIT_COMMITTER_NAME="$MY_NAME"
        export GIT_COMMITTER_EMAIL="$MY_EMAIL"
    fi
  ' \
  --tag-name-filter cat -- --branches --tags

# filter-branch keeps a copy of the old refs under refs/original; drop them
git for-each-ref --format="%(refname)" refs/original/ | xargs -r -n 1 git update-ref -d

# ---- verify ----
T=$(count_trailers)
A=$(count_authored)
echo
echo "After rewrite:"
echo "  Commits with Claude lines in the message: $T"
echo "  Commits authored/committed as Claude:     $A"
if [ "$T" != "0" ] || [ "$A" != "0" ]; then
    echo "Something was left behind. Don't push; send the output above to Claude."
    exit 1
fi
echo "Clean."
echo

# ---- push ----
if git remote get-url origin >/dev/null 2>&1; then
    read -r -p "Force-push the rewritten history to GitHub (origin)? (y/n) " ANS
    if [ "$ANS" = "y" ]; then
        git push --force --all origin
        git push --force --tags origin
        echo
        echo "Done. GitHub's contributor list is cached, so Claude may take up to a day to disappear."
    else
        echo "Not pushed. When ready, run:"
        echo "  git push --force --all origin && git push --force --tags origin"
    fi
else
    echo "No 'origin' remote found, so nothing was pushed."
fi
