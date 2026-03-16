# Ensure ~/.local/bin is in PATH (for Claude Code, etc.)
fish_add_path -g ~/.local/bin

if status is-interactive
    # catppuccin theme (applied here since fish_config theme doesn't work non-interactively)
    set -l theme_file ~/.config/fish/themes/catppuccin-frappe.theme
    if test -f $theme_file
        source $theme_file
    end

    # zoxide (smarter cd)
    zoxide init fish | source

    # eza aliases
    alias ls "eza"
    alias ll "eza -l"
    alias la "eza -la"
    alias lt "eza --tree"

    # bat
    set -x BAT_THEME "Catppuccin Frappe"
end
