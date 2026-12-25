#!/usr/bin/env bash
# Idempotent rickroll PR comment. One source of truth: action.yml and the
# lookup-failure CI test both call this, so the test tests the real thing.
set -u

marker="<!-- rickroll-action -->"
body="$marker
Never gonna give you up. Reviewed by Astley: https://www.youtube.com/watch?v=dQw4w9WgXcQ"

# lookup failure (read-only fork token, API hiccup) must NOT fall through
# to create, or the spam comes back. Capture gh's own exit status: in a
# pipeline the status is head's, which is always 0, so a dead token used to
# look like a successful empty lookup.
# single quotes are deliberate: $m/$me/$pa are jq --arg vars, not shell vars
# shellcheck disable=SC2016
ME="$(gh api user -q .login 2>/dev/null || echo unknown)"
PA="${PR_AUTHOR:-unknown}"
# author-filtered: a stranger's comment carrying the marker is not ours to patch
# $m/$me/$pa are jq --arg vars in single quotes, not shell vars: deliberate
# shellcheck disable=SC2016
JQPROG='.[] | select(.body | startswith($m)) | select(.user.login == $me or .user.login == $pa) | .id'
if resp="$(gh api "repos/$REPO/issues/$PR_NUM/comments" --paginate \
     --jq --arg m "$marker" --arg me "$ME" --arg pa "$PA" "$JQPROG" 2>/dev/null)"; then
  existing="$(printf '%s\n' "$resp" | head -1)"
  if [ -n "$existing" ]; then
    gh api -X PATCH "repos/$REPO/issues/comments/$existing" -f body="$body" >/dev/null \
      || echo "::warning::could not update PR comment"
  else
    gh api "repos/$REPO/issues/$PR_NUM/comments" -f body="$body" >/dev/null \
      || echo "::warning::could not comment (fork PRs get a read-only token; needs pull-requests: write)"
  fi
else
  echo "::warning::PR comment lookup failed; skipping to avoid comment spam"
fi
