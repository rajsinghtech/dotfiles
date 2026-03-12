#!/bin/zsh
set -e

DOTFILES_DIR="${0:a:h}"

# Install Homebrew if not already installed
if ! command -v brew &>/dev/null; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Symlink root dotfiles
for f in .zshrc .zprofile .p10k.zsh; do
    if [ -f "$DOTFILES_DIR/$f" ]; then
        ln -sfn "$DOTFILES_DIR/$f" "$HOME/$f"
        echo "Linked $f"
    fi
done

# Stow all package directories
find "$DOTFILES_DIR" -maxdepth 1 -type d -not -path "$DOTFILES_DIR/.git" -not -path "$DOTFILES_DIR" | while read -r dir; do
    pkg=$(basename "$dir")
    # Skip hidden dirs other than .local
    [[ "$pkg" == .* && "$pkg" != ".local" ]] && continue
    echo "Stowing $pkg..."
    stow --dir="$DOTFILES_DIR" --target="$HOME" --no-folding --adopt -v "$pkg" 2>&1 | { grep -v "BUG in find_stowed_path" || test $? = 1; }
done

# Install Homebrew packages
if command -v brew &>/dev/null && [ -f "$DOTFILES_DIR/brew/Brewfile" ]; then
    echo "Installing Homebrew packages..."
    brew bundle --file="$DOTFILES_DIR/brew/Brewfile"
fi

echo "Done! Restart your shell to apply changes."
