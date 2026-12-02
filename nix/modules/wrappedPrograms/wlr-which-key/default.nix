{ ... }: {
  flake.modules.wlrWhichKey = { pkgs, ... }: {
    programs.wlr-which-key = {
      enable = pkgs.stdenv.hostPlatform.isLinux;
      settings = {
        font = "Hack Nerd Font 12";
        background = "#1e1e2ed0"; # catppuccin mocha
        color = "#cdd6f4";
        border = "#89b4fa";
        separator = " ➜ ";
        border_width = 2;
        corner_r = 10;
        anchor = "center";
        menu = [
          {
            key = "t";
            desc = "Terminal";
            submenu = [
              {
                key = "t";
                desc = "tmux";
                cmd = "ghostty -e /usr/bin/env zsh -c \"tmux new-session -s $USER || tmux a\"";
              }
              {
                key = "n";
                desc = "No tmux";
                cmd = "ghostty";
              }
            ];
          }
          {
            key = "b";
            desc = "Browser";
            submenu = [
              {
                key = "n";
                desc = "New Window";
                cmd = "brave";
              }
              {
                key = "c";
                desc = "chess.com";
                cmd = "brave --new-window https://chess.com";
              }
              {
                key = "p";
                desc = "New Incognito";
                cmd = "brave --incognito";
              }
            ];
          }
          {
            key = "p";
            desc = "Power";
            submenu = [
              {
                key = "l";
                desc = "Lock";
                cmd = "hyprlock";
              }
              {
                key = "s";
                desc = "Suspend";
                cmd = "systemctl suspend";
              }
              {
                key = "r";
                desc = "Reboot";
                cmd = "systemctl reboot";
              }
              {
                key = "o";
                desc = "Power off";
                cmd = "systemctl poweroff";
              }
            ];
          }
        ];
      };
    };
  };
}
