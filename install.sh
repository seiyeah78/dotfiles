#!/bin/bash
set -euo pipefail

repo="$HOME/dotfiles"
bundle=false
update_tools=false
apply_only=false
for option in "$@"; do
  case "$option" in
    -i|--install-formula) bundle=true ;;
    --update-commandline-tools) update_tools=true ;;
    --apply-only) apply_only=true ;;
    -h|--help)
      echo "Usage: install.sh [--apply-only] [-i|--install-formula] [--update-commandline-tools]"
      exit 0 ;;
    *) echo "Unknown option: $option" >&2; exit 1 ;;
  esac
done

if [[ -f "${BASH_SOURCE[0]:-}" ]]; then
  script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
  if [[ -f "$script_dir/.chezmoiroot" ]]; then
    repo=$script_dir
  fi
fi

if ! $apply_only; then
  if [[ $(uname) == Darwin ]]; then
    if ! xcode-select --print-path >/dev/null 2>&1 || $update_tools; then
      touch /tmp/.com.apple.dt.CommandLineTools.installondemand.in-progress
      product=$(softwareupdate -l | awk -F 'Label: ' '/Label: Command Line Tools/ {name=$2} END {print name}')
      if [[ -n "$product" ]]; then
        sudo softwareupdate -i "$product"
      fi
    fi
    if [[ -x /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
    if ! command -v brew >/dev/null; then
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
      fi
    fi
  fi
  if [[ ! -e "$repo" ]]; then
    git clone https://github.com/seiyeah78/dotfiles.git "$repo"
    bundle=true
  fi
  command -v chezmoi >/dev/null || brew install chezmoi
fi

cd "$repo"
[[ -f .chezmoiroot ]] || { echo "Missing .chezmoiroot in $repo" >&2; exit 1; }
chezmoi --version
if [[ -L "$HOME/.config" ]]; then
  echo "Please migrate the ~/.config directory symlink first." >&2
  exit 1
fi

# Only detach links created by the previous installer. Preserve local files
# (e.g. Vim sessions and Karabiner backups) left in the old directories.
detach_link() {
  local target="$HOME/$1" old="$repo/$1" tmp
  [[ -L "$target" && "$(readlink "$target")" == "$old" ]] || return 0
  echo "Migrating $target"
  if [[ -d "$old" ]]; then
    tmp=$(mktemp -d "$HOME/.dotfiles-migration.XXXXXXXX")
    cp -Rp "$old" "$tmp/data"
    unlink "$target"
    mv "$tmp/data" "$target"
    rmdir "$tmp"
  else
    unlink "$target"
  fi
}

for source in home/dot_*; do
  [[ $source == home/dot_config ]] || detach_link ".${source#home/dot_}"
done
for source in home/dot_config/*; do
  detach_link ".config/${source##*/}"
done
chezmoi --source "$repo" apply
if $apply_only; then exit 0; fi

if $bundle; then brew bundle; fi
command -v mise >/dev/null || brew install mise
(cd "$HOME" && mise install)
zinit="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
if [[ ! -d "$zinit" ]]; then
  git clone https://github.com/zdharma-continuum/zinit.git "$zinit"
fi
