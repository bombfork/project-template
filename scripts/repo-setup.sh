#!/usr/bin/env bash
# Applies on GitHub the settings every bombfork repository shares, which a
# template cannot carry: pull requests merged by rebase only, and the ruleset
# of .github/ruleset.json on the default branch.
#
# Usage: repo-setup.sh [owner/name]    (default: the origin of this clone)
#
# It can be run again: settings are set, not toggled, and the ruleset is
# replaced when one with the same name exists. Needs gh, authenticated as an
# administrator of the repository.
set -euo pipefail

ruleset="$(dirname "$0")/../.github/ruleset.json"
repo=${1:-$(gh repo view --json nameWithOwner --jq .nameWithOwner)}

echo "settings of $repo"
gh api --silent -X PATCH "repos/$repo" \
  -F allow_rebase_merge=true \
  -F allow_merge_commit=false \
  -F allow_squash_merge=false \
  -F allow_update_branch=true \
  -F delete_branch_on_merge=true \
  -F has_wiki=false \
  -F has_projects=false

name=$(sed -n 's/^  "name": "\(.*\)",$/\1/p' "$ruleset")
if [ -z "$name" ]; then
  echo "no name found in $ruleset" >&2
  exit 1
fi
if ! id=$(gh api "repos/$repo/rulesets" --jq ".[] | select(.name == \"$name\") | .id" 2>&1); then
  case "$id" in
    *"make this repository public"*)
      # Not an error of the setup: nothing here can change it.
      echo "ruleset \"$name\": NOT applied. GitHub has no rulesets for a private repository on the plan of $repo: main is not protected." >&2
      exit 0
      ;;
  esac
  echo "$id" >&2
  exit 1
fi
if [ -n "$id" ]; then
  echo "ruleset \"$name\": replaced"
  gh api --silent -X PUT "repos/$repo/rulesets/$id" --input "$ruleset"
else
  echo "ruleset \"$name\": created"
  gh api --silent -X POST "repos/$repo/rulesets" --input "$ruleset"
fi
