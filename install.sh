#!/usr/bin/env bash
set -e

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

# Install Homebrew if not present
if command -v brew &>/dev/null; then
    echo "brew already installed"
else
    echo "installing homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    # Add brew to PATH for the rest of this script
    if [ "$(uname)" = "Linux" ]; then
        eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
    else
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
fi

# Install packages
brew install fish fzf ripgrep lazygit fd zoxide eza bat

# Install Claude Code (auto-updates)
if command -v claude &>/dev/null; then
    echo "claude code already installed"
else
    curl -fsSL https://claude.ai/install.sh | bash
fi

# Install fisher and catppuccin theme
if ! fish -c 'type -q fisher'; then
    fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher'
fi
fish -c 'fisher install catppuccin/fish'
# Install catppuccin for bat
BAT_THEMES_DIR="$(bat --config-dir)/themes"
mkdir -p "$BAT_THEMES_DIR"
curl -fsSL https://raw.githubusercontent.com/catppuccin/bat/main/themes/Catppuccin%20Frappe.tmTheme -o "$BAT_THEMES_DIR/Catppuccin Frappe.tmTheme"
bat cache --build
fish -c 'yes | fish_config theme save "Catppuccin Frappe"' || fish -c 'echo "y" | fish_config theme save catppuccin-frappe' || echo "warning: could not set fish theme automatically"

# Set fish as default shell

FISH_PATH="$(which fish)"
if ! grep -qxF "$FISH_PATH" /etc/shells; then
    echo "adding $FISH_PATH to /etc/shells"
    if [ "$(id -u)" -eq 0 ]; then
        echo "$FISH_PATH" >> /etc/shells
    else
        echo "$FISH_PATH" | sudo tee -a /etc/shells
    fi
fi

if [ "$SHELL" != "$FISH_PATH" ]; then
    echo "changing default shell to fish"
    chsh -s "$FISH_PATH" || echo "chsh failed — you may need to run: chsh -s $FISH_PATH"
else
    echo "fish is already the default shell"
fi

# Add brew to fish PATH
fish -c 'set -q fish_user_paths; or set -U fish_user_paths'
if [ "$(uname)" = "Linux" ]; then
    fish -c 'fish_add_path /home/linuxbrew/.linuxbrew/bin'
else
    fish -c 'fish_add_path /opt/homebrew/bin'
fi

link() {
    local src="$DOTFILES_DIR/$1"
    local dst="$HOME/$2"

    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
        echo "backing up $dst -> ${dst}.bak"
        mv "$dst" "${dst}.bak"
    fi

    ln -sf "$src" "$dst"
    echo "linked $dst -> $src"
}

link "config.fish" ".config/fish/config.fish"

echo "done"
