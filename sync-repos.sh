#!/usr/bin/env bash
#
# sync-repos.sh — Clone or pull the latest for every repo listed in repos.txt
#
# repos.txt format (one per line):
#   <github-repo-name>  <local-folder-name>
#
# Usage:
#   ./sync-repos.sh              # uses default branch (master)
#   ./sync-repos.sh main         # override branch name

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPOS_FILE="${SCRIPT_DIR}/repos.txt"
GH_ORG="helloamitkr"
BRANCH="${1:-master}"

if [[ ! -f "$REPOS_FILE" ]]; then
  echo "ERROR: $REPOS_FILE not found"
  exit 1
fi

echo "=== Syncing repos (branch: $BRANCH) ==="
echo ""

while IFS= read -r line || [[ -n "$line" ]]; do
  # skip blank lines and comments
  [[ -z "$line" || "$line" == \#* ]] && continue

  repo_name=$(echo "$line" | awk '{print $1}')
  local_dir=$(echo "$line" | awk '{print $2}')

  # fall back to repo name if no local dir specified
  [[ -z "$local_dir" ]] && local_dir="$repo_name"

  target="${SCRIPT_DIR}/${local_dir}"
  remote_url="https://github.com/${GH_ORG}/${repo_name}.git"

  if [[ -d "${target}/.git" ]]; then
    echo "→ Pulling latest for ${local_dir} ..."
    git -C "$target" fetch origin "$BRANCH" 2>/dev/null
    git -C "$target" checkout "$BRANCH" 2>/dev/null
    git -C "$target" pull origin "$BRANCH"
  else
    echo "→ Cloning ${repo_name} into ${local_dir} ..."
    git clone -b "$BRANCH" "$remote_url" "$target"
  fi

  echo ""
done < "$REPOS_FILE"

echo "=== Done ==="
