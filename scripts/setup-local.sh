#!/usr/bin/env bash
# Local preview setup for khyst.github.io (Jekyll / github-pages gem).
#
# Usage (run from anywhere):
#   bash scripts/setup-local.sh            # install Ruby + Bundler + gems
#   bash scripts/setup-local.sh --serve    # install, then serve at http://localhost:4000
#
# Supported: Windows (Git Bash), Ubuntu/Debian (incl. WSL), Fedora, macOS (Homebrew).

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVE=false
[[ "${1:-}" == "--serve" ]] && SERVE=true

info() { printf '\033[1;34m[setup]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) OS=windows ;;
  Darwin*)              OS=mac ;;
  Linux*)               OS=linux ;;
  *)                    die "Unsupported OS: $(uname -s)" ;;
esac
info "Detected OS: $OS"

# ---------------------------------------------------------------- Ruby
add_windows_ruby_to_path() {
  # winget/RubyInstaller puts Ruby in C:\RubyXX-x64; the current shell's PATH
  # won't have it yet, so look for it explicitly.
  local dir
  for dir in /c/Ruby3*-x64/bin; do
    [[ -x "$dir/ruby.exe" ]] && export PATH="$dir:$PATH" && return 0
  done
  return 1
}

install_ruby() {
  case "$OS" in
    windows)
      command -v winget >/dev/null || die "winget not found. Install Ruby+Devkit manually from https://rubyinstaller.org and re-run."
      info "Installing Ruby 3.3 + DevKit via winget (a UAC prompt may appear)..."
      winget install --id RubyInstallerTeam.RubyWithDevKit.3.3 -e \
        --accept-package-agreements --accept-source-agreements
      add_windows_ruby_to_path || die "Ruby installed but not found. Open a new terminal and re-run this script."
      info "Installing MSYS2 toolchain for native gems (ridk install)..."
      ridk install 1 3
      ;;
    mac)
      command -v brew >/dev/null || die "Homebrew not found. Install it from https://brew.sh and re-run."
      brew install ruby
      local prefix; prefix="$(brew --prefix ruby)"
      export PATH="$prefix/bin:$(gem environment gemdir 2>/dev/null || echo "$prefix")/bin:$PATH"
      warn "Add this to your shell profile: export PATH=\"$prefix/bin:\$PATH\""
      ;;
    linux)
      if command -v apt-get >/dev/null; then
        sudo apt-get update
        sudo apt-get install -y ruby-full build-essential zlib1g-dev
      elif command -v dnf >/dev/null; then
        sudo dnf install -y ruby ruby-devel gcc gcc-c++ make redhat-rpm-config zlib-devel
      else
        die "No apt-get/dnf found. Install Ruby (>= 3.0) with dev headers manually."
      fi
      ;;
  esac
}

[[ "$OS" == windows ]] && ! command -v ruby >/dev/null && add_windows_ruby_to_path || true

if command -v ruby >/dev/null; then
  info "Ruby found: $(ruby -v)"
else
  install_ruby
  command -v ruby >/dev/null || die "Ruby installation failed."
  info "Ruby installed: $(ruby -v)"
fi

# macOS system Ruby (2.6) is too old for current Bundler/gems.
if ! ruby -e 'exit(Gem::Version.new(RUBY_VERSION) >= Gem::Version.new("3.0") ? 0 : 1)'; then
  if [[ "$OS" == mac ]]; then
    warn "Ruby $(ruby -e 'print RUBY_VERSION') is too old; installing Homebrew Ruby."
    install_ruby
  else
    die "Ruby >= 3.0 is required (found $(ruby -e 'print RUBY_VERSION'))."
  fi
fi

# ---------------------------------------------------------------- Bundler
if ! command -v bundle >/dev/null; then
  info "Installing Bundler..."
  if [[ "$OS" == windows ]]; then gem install bundler; else gem install --user-install bundler; fi
  export PATH="$(ruby -e 'print Gem.user_dir')/bin:$PATH"
fi
info "Bundler: $(bundle -v)"

# ---------------------------------------------------------------- Gems
cd "$REPO_ROOT"
# Install gems inside the repo (vendor/bundle, already in .gitignore) so no sudo is needed.
bundle config set --local path 'vendor/bundle'
info "Installing gems from Gemfile (first run can take several minutes)..."
bundle install

info "Done. Start the local server with:"
echo "    cd \"$REPO_ROOT\" && bundle exec jekyll serve --livereload"
echo "    then open http://localhost:4000"

if $SERVE; then
  exec bundle exec jekyll serve --livereload
fi
