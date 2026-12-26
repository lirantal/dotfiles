#!/usr/bin/env bash
set -euo pipefail
umask 077

repo_dir=$(mktemp -d "${TMPDIR:-/tmp}/git-signing-check.XXXXXXXX")
trap 'rm -rf -- "$repo_dir"' EXIT

git -C "$repo_dir" init --quiet --template=
git -C "$repo_dir" -c core.hooksPath=/dev/null commit --quiet --allow-empty \
  -m "Test Git SSH commit signing"
git -C "$repo_dir" verify-commit HEAD
git -C "$repo_dir" log -1 --format='Commit %h signature status: %G?'
