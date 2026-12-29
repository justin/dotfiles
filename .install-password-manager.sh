#!/usr/bin/env zsh
#
# Install 1Password CLI upon launch.

set -e

source "$HOME/.local/share/chezmoi/files/functions/_logging"
source "$HOME/.local/share/chezmoi/files/functions/_utilities"

if [ -n "${CODESPACES}" ] || [ -n "${CI}" ]; then
  info "Exit. Skip install-password-manager for non interactive shells."
  exit
fi

if [ "$(hostname)" = "nas" ]; then
  info "Exit. Skip install-password-manager for NAS."
  exit
fi

if type_exists 'op'; then
  exit 0
fi

is_macos || is_linux || fail "Unsupported OS. Only macOS and Linux are supported."
if ! type_exists 'brew'; then
  fail "Install the 1Password CLI, then run this again: https://developer.1password.com/docs/cli/get-started/"
fi

info "Installing 1Password CLI"
brew install 1password-cli
