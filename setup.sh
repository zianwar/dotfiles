#!/bin/bash
set -e

# Ensure script is run from ~/.dotfiles
if [[ "$PWD" != "$HOME/.dotfiles" ]]; then
  echo "Error: This script must be run from the ~/.dotfiles directory."
  exit 1
fi

# Define packages to be installed for ubuntu here, for macOS they are listed in ./Brewfile
UBUNTU_PACKAGES=(zsh fzf eza tree)

sync() {
  [ -e ~/.environment ] || ln -fs "$PWD/.environment" ~/.environment
  [ -e ~/.zshrc ] || ln -fs "$PWD/.zshrc" ~/.zshrc
  [ -e ~/.aliases ] || ln -fs "$PWD/.aliases" ~/.aliases
  [ -e ~/.exports ] || ln -fs "$PWD/.exports" ~/.exports
  [ -e ~/.functions ] || ln -fs "$PWD/.functions" ~/.functions
  [ -e ~/.vimrc ] || ln -fs "$PWD/.vimrc" ~/.vimrc
  [ -f "$PWD/.gitconfig" ] && { [ -e ~/.gitconfig ] || ln -fs "$PWD/.gitconfig" ~/.gitconfig; }
  [ -e ~/.gitignore_global ] || ln -fs "$PWD/.gitignore_global" ~/.gitignore_global
  [ -e ~/.ripgreprc ] || ln -fs "$PWD/.ripgreprc" ~/.ripgreprc
  mkdir -p ~/.config/ghostty
  [ -e ~/.config/ghostty/config.ghostty ] || ln -fs "$PWD/ghostty/config.ghostty" ~/.config/ghostty/config.ghostty

  touch ~/.hushlogin
}

clean() {
  force=0
  for arg in "$@"; do
    if [[ "$arg" == "--force" ]]; then
      force=1
    fi
  done

  if [[ $force -eq 0 ]]; then
    echo "Are you sure you want to remove all linked dotfiles from your home directory? [y/N]"
    read -r confirm
    if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
      echo "Aborted."
      return
    fi
  fi

  rm -f ~/.environment
  rm -f ~/.zshrc
  rm -f ~/.aliases
  rm -f ~/.exports
  rm -f ~/.functions
  rm -f ~/.tmux.conf
  rm -f ~/.vimrc
  rm -f ~/.gitconfig
  rm -f ~/.gitignore_global
  rm -f ~/.ripgreprc
  rm -f ~/.config/ghostty/config.ghostty
  echo "Cleanup complete."
}

install_packages() {
  echo "Installing packages..."

  if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    echo "Running on Linux OS. Installing packages using apt..."
    sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y
    sudo apt install -y "${UBUNTU_PACKAGES[@]}"

    # Install Ctop
    sudo wget https://github.com/bcicen/ctop/releases/download/v0.7.7/ctop-0.7.7-linux-amd64 -O /usr/local/bin/ctop
    sudo chmod +x /usr/local/bin/ctop

  elif [[ "$OSTYPE" == "darwin"* ]]; then
    echo "Running on macOS. Installing packages using Homebrew..."
    if ! command -v brew >/dev/null; then
      echo "Homebrew not found. Installing Homebrew..."
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
    # Install packages listed in Brewfile
    brew bundle
  else
    echo "Unsupported OS: $OSTYPE"
    exit 1
  fi

  install_uv
}

install_uv() {
  export PATH="$HOME/.local/bin:$PATH"

  if [ ! -x "$HOME/.local/bin/uv" ]; then
    echo "Installing uv (Python version & package manager)..."
    curl -LsSf https://astral.sh/uv/install.sh | UV_NO_MODIFY_PATH=1 sh
  else
    echo "Updating uv..."
    "$HOME/.local/bin/uv" self update
  fi

  echo "Installing latest stable Python with uv..."
  "$HOME/.local/bin/uv" python install --default --preview-features python-install-default
  "$HOME/.local/bin/uv" python upgrade

  echo "Installing Python CLI tools with uv..."
  "$HOME/.local/bin/uv" tool install ipython
  "$HOME/.local/bin/uv" tool upgrade --all
}

install_zsh_plugins() {
  ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.dotfiles/oh-my-zsh/custom}"

  local plugins=(
    "https://github.com/zsh-users/zsh-syntax-highlighting|zsh-syntax-highlighting"
    "https://github.com/zsh-users/zsh-autosuggestions|zsh-autosuggestions"
    "https://github.com/zsh-users/zsh-completions|zsh-completions"
    "https://github.com/Aloxaf/fzf-tab|fzf-tab"
  )

  for entry in "${plugins[@]}"; do
    local url="${entry%%|*}"
    local name="${entry##*|}"
    local dest="$ZSH_CUSTOM/plugins/$name"
    if [ ! -d "$dest" ]; then
      git clone "$url" "$dest"
    else
      echo "Plugin $name already installed, skipping."
    fi
  done
}
case "$1" in
sync)
  sync
  ;;
clean)
  shift
  clean "$@"
  ;;
install_zsh_plugins|install)
  install_zsh_plugins
  ;;
install_packages|install-packages)
  install_packages
  ;;
install_uv|install-uv)
  install_uv
  ;;
*)
  echo "Usage: $0 {sync|clean|install_zsh_plugins|install_packages|install_uv}"
  echo "Aliases: install, install-packages, install-uv"
  exit 1
  ;;
esac
