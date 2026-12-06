#!/usr/bin/env bash
set -euo pipefail

ENV_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_SRC="$ENV_DIR/home/tyler"
ETC_SRC="$ENV_DIR/etc"

if [[ $EUID -eq 0 ]]; then
  echo "run this as your normal user, not root. it uses sudo where needed." >&2
  exit 1
fi

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }

install_file() {
  local src="$1" dest="$2" sudo_cmd="${3:-}"
  if [[ -e "$dest" ]] && ! cmp -s "$src" "$dest"; then
    $sudo_cmd cp -a "$dest" "$dest.bak"
    echo "  backed up $dest -> $dest.bak"
  fi
  $sudo_cmd install -D -m "$(stat -c %a "$src")" "$src" "$dest"
  echo "  $dest"
}

step "enable COPR repos (keyd, ghostty)"
sudo dnf install -y dnf5-plugins
sudo dnf copr enable -y alternateved/keyd
sudo dnf copr enable -y scottames/ghostty

step "install packages"
PACKAGES=(
  zsh eza bat
  vim-enhanced neovim
  git gcc make curl ripgrep fd-find fzf
  rustup openssl-devel
  keyd ghostty
)
sudo dnf install -y "${PACKAGES[@]}"

step "rust toolchain"
if [[ -x "$HOME/.cargo/bin/rustup" ]]; then
  "$HOME/.cargo/bin/rustup" update
else
  rustup-init -y --no-modify-path --default-toolchain stable
fi
"$HOME/.cargo/bin/rustup" component add rust-analyzer

step "setting up lazyvim starter"
if [[ ! -e "$HOME/.config/nvim/init.lua" ]]; then
  git clone --depth 1 https://github.com/LazyVim/starter "$HOME/.config/nvim"
  rm -rf "$HOME/.config/nvim/.git"
else
  echo "  ~/.config/nvim already exists; leaving it in place"
fi

step "copying home configs"
while IFS= read -r -d '' f; do
  install_file "$f" "$HOME/${f#"$HOME_SRC"/}"
done < <(find "$HOME_SRC" -type f -print0)
chmod 700 "$HOME/.ssh" 2>/dev/null || true

step "copying /etc configs"
while IFS= read -r -d '' f; do
  install_file "$f" "/etc/${f#"$ETC_SRC"/}" sudo
done < <(find "$ETC_SRC" -type f -print0)

step "enabling keyd"
sudo systemctl enable --now keyd
sudo keyd reload

step "setting zsh as login shell"
if [[ "$(getent passwd "$USER" | cut -d: -f7)" != "/usr/bin/zsh" ]]; then
  sudo usermod -s /usr/bin/zsh "$USER"
  echo "  changed; takes effect at next login"
else
  echo "  already zsh"
fi

step "installing neovim plugins"
nvim --headless "+Lazy! restore" +qa

step "done!"
echo "log out and back in so the zsh login shell takes effect"
