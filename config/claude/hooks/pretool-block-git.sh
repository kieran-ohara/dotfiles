#!/bin/bash
INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

if echo "$COMMAND" | grep -q 'git -C'; then
  echo "BLOCKED: Do not use git -C. Run git from the current repo with absolute paths, or for another checkout use a subshell, e.g. (cd <path> && git status), so the working directory does not move." >&2
  exit 2
fi

if echo "$COMMAND" | grep -qE 'git add (\.|-A|--all)([[:space:]]|$)'; then
  echo "BLOCKED: Do not use 'git add .' or 'git add -A'. Always explicitly list the specific files to stage." >&2
  exit 2
fi

exit 0
