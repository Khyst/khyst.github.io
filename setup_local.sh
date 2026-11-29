#!/usr/bin/env bash
# Set up a local Jekyll environment for previewing this site (Ubuntu/Debian).
#
# Usage:
#   ./setup_local.sh           # install dependencies only
#   ./setup_local.sh --serve   # install, then start the local server
#   ./setup_local.sh --serve --port 4001   # if port 4000 is already in use
#
# After setup, preview with:
#   bundle exec jekyll serve   # then open http://localhost:4000
set -euo pipefail

cd "$(dirname "$0")"

# 1. System packages: Ruby, headers for native gems (ruby-dev), compiler, bundler
PKGS=(ruby-full ruby-dev ruby-bundler build-essential zlib1g-dev)
MISSING=()
for p in "${PKGS[@]}"; do
  dpkg -s "$p" >/dev/null 2>&1 || MISSING+=("$p")
done

if [ ${#MISSING[@]} -gt 0 ]; then
  echo "==> Installing system packages: ${MISSING[*]}"
  sudo apt-get update
  sudo apt-get install -y "${MISSING[@]}"
else
  echo "==> System packages already installed"
fi

# 2. Install gems into the project (vendor/bundle) so no sudo is needed for gems
echo "==> Installing gems (vendor/bundle)"
bundle config set --local path vendor/bundle
bundle install

echo
echo "==> Done. Start the local server with:"
echo "    bundle exec jekyll serve"
echo "    then open http://localhost:4000"

# 3. Optionally start the server
if [ "${1:-}" = "--serve" ]; then
  shift
  exec bundle exec jekyll serve "$@"   # e.g. ./setup_local.sh --serve --port 4001
fi
