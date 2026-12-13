update_eww() {
    theme=$1
    case $theme in
      "catppuccin")
        ln -sf ~/.config/eww/themes/catppuccin-mocha.scss ~/.config/eww/themes/theme.scss
        ;;
      "tokyonight")
        ln -sf ~/.config/eww/themes/tokyonight.scss ~/.config/eww/themes/theme.scss
        ;;
      "gruvbox")
        ln -sf ~/.config/eww/themes/gruvbox.scss ~/.config/eww/themes/theme.scss
        ;;
    esac
}

update_wofi() {
    theme=$1
    case $theme in
      "catppuccin")
        ln -sf ~/.config/wofi/themes/catppuccin-mocha.css ~/.config/wofi/themes/theme.css
        ;;
      "tokyonight")
        ln -sf ~/.config/wofi/themes/tokyonight.css ~/.config/wofi/themes/theme.css
        ;;
      "gruvbox")
        ln -sf ~/.config/wofi/themes/gruvbox.css ~/.config/wofi/themes/theme.css
        ;;
    esac
}

update_alacritty() {
    theme=$1
    case $theme in
      "catppuccin")
        ln -f ~/.config/alacritty/themes/catppuccin-mocha.toml ~/.config/alacritty/themes/theme.toml
        ;;
      "tokyonight")
        ln -f ~/.config/alacritty/themes/tokyonight.toml ~/.config/alacritty/themes/theme.toml
        ;;
      "gruvbox")
        ln -f ~/.config/alacritty/themes/gruvbox-hard-dark.toml ~/.config/alacritty/themes/theme.toml
        ;;
    esac
}
