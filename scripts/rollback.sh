#!/usr/bin/env bash
set -euo pipefail
[[ "$SERVICE" =~ ^[a-z][a-z0-9-]{2,29}$ ]]
[[ "$REVISION" =~ ^[a-f0-9]{40}$ ]]
git rev-list --first-parent HEAD | grep -Fx "$REVISION" >/dev/null || {
  echo "::error::Select a commit from platform main history"
  exit 1
}

file="terraform/services/prod/$SERVICE.json"
digest=$(git show "$REVISION:$file" | jq -er '.image.digest')
current=$(jq -er '.image.digest' "$file")
[[ "$digest" =~ ^sha256:[a-f0-9]{64}$ && "$current" =~ ^sha256:[a-f0-9]{64}$ ]]
if [[ "$digest" == "$current" ]]; then
  echo "::notice::Already the approved image"
  exit 0
fi

branch="feature/rollback-$SERVICE-$GITHUB_RUN_ID-$GITHUB_RUN_ATTEMPT"
git switch -c "$branch"
jq --arg digest "$digest" '.image.digest = $digest' "$file" > "$RUNNER_TEMP/rollback.json"
cp "$RUNNER_TEMP/rollback.json" "$file"
user_id=$(gh api "/users/${APP_SLUG}%5Bbot%5D" --jq '.id')
git config user.name "${APP_SLUG}[bot]"
git config user.email "${user_id}+${APP_SLUG}[bot]@users.noreply.github.com"
git commit -m "Roll back $SERVICE production image" -- "$file"
git push origin "$branch"
gh pr create --repo team-delta-golden-path/linkly-platform \
  --base main --head "$branch" --title "Roll back $SERVICE (prod)" \
  --body "Restore $digest from $REVISION in place of $current. Confirm this version was healthy, remains in ECR and supports the current schema. Check for competing promotions and review the plan. Requires two approvals."
