#!/usr/bin/env bash
# Sync main -> public-release (without 项目介绍/) and push to the public remote.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if ! git remote get-url public &>/dev/null; then
  echo "error: remote 'public' is not configured" >&2
  exit 1
fi

current_branch="$(git branch --show-current)"
trap 'git checkout -q "$current_branch" 2>/dev/null || true' EXIT

git fetch origin
git checkout public-release
git merge origin/main --no-edit

if git ls-files --error-unmatch 项目介绍 &>/dev/null; then
  git rm -r --cached 项目介绍
fi

if ! grep -qx '项目介绍/' .gitignore 2>/dev/null; then
  printf '\n# Public release only\n项目介绍/\n' >> .gitignore
  git add .gitignore
fi

if ! git diff --cached --quiet || ! git diff --quiet; then
  git commit -m "chore: sync public release without 项目介绍"
fi

git push public public-release:main
git checkout -q "$current_branch"
echo "Pushed to public remote: $(git remote get-url public)"
