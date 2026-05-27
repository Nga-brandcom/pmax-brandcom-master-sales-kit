#!/usr/bin/env bash
set -euo pipefail

REPO_NAME="pmax-brandcom-master-sales-kit"
USER_NAME="${GITHUB_USER:-nga-brandcom}"

if ! command -v git >/dev/null 2>&1; then
  echo "git is required but not installed."
  exit 1
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI is not installed."
  echo "Install with: brew install gh"
  echo "Then run: gh auth login"
  exit 1
fi

if [ ! -d .git ]; then
  git init
  git branch -M main
fi

git add .
git commit -m "Ship BrandCom master sales kit BOM HTML" || true

if ! gh repo view "$USER_NAME/$REPO_NAME" >/dev/null 2>&1; then
  gh repo create "$USER_NAME/$REPO_NAME" --public --source=. --remote=origin --push
else
  git remote remove origin 2>/dev/null || true
  git remote add origin "https://github.com/$USER_NAME/$REPO_NAME.git"
  git push -u origin main
fi

gh api \
  --method POST \
  -H "Accept: application/vnd.github+json" \
  "/repos/$USER_NAME/$REPO_NAME/pages" \
  -f source.branch=main \
  -f source.path=/ \
  >/dev/null 2>&1 || true

echo "Live URL:"
echo "https://$USER_NAME.github.io/$REPO_NAME/"
