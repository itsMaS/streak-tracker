#!/bin/sh
# Stop: send Claude back once if work isn't committed on main and pushed.
# stop_hook_active means it was already sent back, so let it finish.
grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true' && exit 0
cd "$CLAUDE_PROJECT_DIR" || exit 0

problem=
[ "$(git symbolic-ref -q --short HEAD)" = main ] || problem="$problem not on main;"
[ -z "$(git status --porcelain)" ] || problem="$problem uncommitted changes;"
[ -z "$(git rev-list HEAD --not origin/main)" ] || problem="$problem commits not pushed to origin/main;"
[ -z "$problem" ] && exit 0

echo "Repo rule: finished work must be on main and pushed. Found:$problem" >&2
echo "If the task is done, commit on main and run 'git push origin main'. If it isn't (you need an answer, or work is still running), say so and stop." >&2
exit 2
