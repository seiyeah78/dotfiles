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
replace_link_with_copy() {
  local target=$1 staging
  staging=$(mktemp -d "$HOME/.dotfiles-migration.XXXXXXXX")
  if [[ -d "$target" ]]; then
    cp -Rp "$target/." "$staging/data" || {
      echo "Could not copy $target. Partial copy: $staging/data" >&2
      return 1
    }
  elif ! cp -pL "$target" "$staging/data"; then
    echo "Could not copy $target. Partial copy: $staging/data" >&2
    return 1
  fi

  mv "$target" "$staging/original-link"
  if ! mv "$staging/data" "$target"; then
    mv "$staging/original-link" "$target"
    return 1
  fi
  unlink "$staging/original-link"
  rmdir "$staging"
}

# Match links from the old installer, including equivalent relative links.
detach_link() {
  local target="$HOME/$1" old="$repo/$1" link link_dir old_dir
  [[ -L "$target" ]] || return 0
  link=$(readlink "$target")
  if [[ "$link" != "$old" ]]; then
    [[ "${link##*/}" == "${old##*/}" ]] || return 0
    [[ "$link" == /* ]] || link="${target%/*}/$link"
    link_dir=$(cd -P -- "${link%/*}" 2>/dev/null && pwd) || return 0
    old_dir=$(cd -P -- "${old%/*}" 2>/dev/null && pwd) || return 0
    [[ "$link_dir" == "$old_dir" ]] || return 0
  fi
  echo "Migrating $target"
  if [[ -d "$target" || -f "$target" ]]; then
    replace_link_with_copy "$target"
  elif [[ -e "$target" ]]; then
    echo "Cannot copy $target: the symlink target is not a regular file or directory." >&2
    return 1
  else
    unlink "$target"
  fi
}

if [[ -L "$HOME/.config" ]]; then
  if [[ ! -d "$HOME/.config" ]]; then
    echo "Cannot migrate $HOME/.config: the symlink does not point to a directory." >&2
    exit 1
  fi
  echo "Migrating $HOME/.config"
  replace_link_with_copy "$HOME/.config"
fi

for source in home/dot_*; do
  [[ $source == home/dot_config ]] || detach_link ".${source#home/dot_}"
done
# The old installer linked every top-level entry, including local-only settings.
for target in "$HOME/.config/"* "$HOME/.config/".[!.]* "$HOME/.config/"..?*; do
  detach_link ".config/${target##*/}"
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
