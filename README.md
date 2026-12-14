# dotfiles

Personal [dotfiles](https://www.quora.com/What-are-dotfiles) and command line configs.

Includes:

- Ghostty config
- [oh-my-zsh](https://github.com/ohmyzsh/ohmyzsh)
- shell functions & aliases
- brew formulas (`Brewfile`)
- standalone `uv` Python setup
- ripgrep & git configs

## Install

- **Quick install**
  One line install script:

  ```bash
  curl -sSL https://pub.anw.sh/get-dotfiles.sh | bash
  ```

- **Clone this repo**

  ```bash
  git clone https://github.com/zianwar/dotfiles.git ~/.dotfiles
  cd ~/.dotfiles
  git submodule update --init
  ```

- **Run setup script**

  ```bash
  ./setup.sh install_zsh_plugins   # Install zsh plugins (alias: install)
  ./setup.sh sync                  # Symlink dotfiles into ~/
  ./setup.sh install_packages      # Install OS packages (Brewfile/apt) + uv & Python (alias: install-packages)
  ./setup.sh install_uv            # Install/update standalone uv, latest Python, and tools (alias: install-uv)
  ```

## Clean up

To remove all linked dotfiles:

```bash
./setup.sh clean
```

---

### Apps I use not listed in [Brewfile](./Brewfile)
