#!/usr/bin/env bash
set -euo pipefail
clone_if_missing() {
  local remote=$1 dir=$2
  if [[ -e "$dir" || -L "$dir" ]]; then echo "Keep existing $dir"; return; fi
  mkdir -p "$(dirname "$dir")"
  git clone --depth 1 "$remote" "$dir"
}
clone_if_missing https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
custom=${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}
clone_if_missing https://github.com/romkatv/powerlevel10k.git "$custom/themes/powerlevel10k"
clone_if_missing https://github.com/zsh-users/zsh-autosuggestions.git "$custom/plugins/zsh-autosuggestions"
clone_if_missing https://github.com/zsh-users/zsh-syntax-highlighting.git "$custom/plugins/zsh-syntax-highlighting"
echo 'Restore ~/.p10k.zsh from backup or run p10k configure.'
