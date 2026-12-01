#!/usr/bin/env bash
# PreToolUse hook (matcher: Bash). Blocks git commit / gh pr commands whose text carries an
# AI attribution trailer, enforcing the rule in ~/.claude/CLAUDE.md deterministically.
# Exit 2 = block the tool call; stderr is shown to Claude so it can retry without the trailer.
set -euo pipefail
cmd="$(jq -r '.tool_input.command // empty' 2>/dev/null || true)"
[ -n "$cmd" ] || exit 0
if printf '%s' "$cmd" | grep -qE '(^|[;&|[:space:]])(git[[:space:]]+(-[^[:space:]]+[[:space:]]+)*commit|gh[[:space:]]+pr[[:space:]]+(create|edit))' \
   && printf '%s' "$cmd" | grep -qiE 'co-authored-by|generated with|🤖'; then
  echo "Blocked: commit messages and PR descriptions must not carry Co-Authored-By / Generated with attribution (see ~/.claude/CLAUDE.md). Re-run without the trailer." >&2
  exit 2
fi
exit 0
