{ self, lib, ... }:
{
  flake.modules.wlrWhichKey =
    { config, pkgs, ... }:
    let
      terminal = config.custom.terminal;
    in
    {
      config = {
        programs.wlr-which-key = {
          enable = pkgs.stdenv.hostPlatform.isLinux;
          settings = {
            font = "Hack Nerd Font 20";
            background = "#1e1e2ed0";
            color = "#cdd6f4";
            border = "#89b4fa";
            separator = " ➜ ";
            border_width = 2;
            corner_r = 10;
            anchor = "center";
            menu = [
              {
                key = "l";
                desc = "lights";
                submenu = [
                  {
                    key = "s";
                    desc = "scenes";
                    submenu = [
                      {
                        key = "h";
                        desc = "high";
                        cmd = "openhue set scene high";
                      }
                      {
                        key = "f";
                        desc = "Find scene";
                        cmd = " openhue set scene \"`openhue get scene --json | jq -r '.[].Name' | sort | uniq | wofi --matching fuzzy -d --insensitive`\"";
                      }
                    ];
                  }
                ];
              }
              {
                key = "t";
                desc = "Terminal";
                submenu = [
                  {
                    key = "n";
                    desc = "new terminal";
                    submenu = [
                      {
                        key = "t";
                        desc = "tmux";
                        cmd = terminal.runApp {
                          cmd = "/usr/bin/env zsh -c \"tmux new-session -s $USER || tmux a\"";
                        };
                      }
                      {
                        key = "n";
                        desc = "No tmux";
                        cmd = lib.getExe terminal;
                      }
                    ];
                  }
                ];
              }
              {
                key = "m";
                desc = "Messaging";
                submenu = [
                  {
                    key = "d";
                    desc = "discord";
                    cmd = "discord";
                  }
                  {
                    key = "s";
                    desc = "signal";
                    cmd = "signal-desktop";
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
                    key = "h";
                    desc = "Chromium";
                    submenu = [
                      {
                        key = "n";
                        desc = "New Window";
                        cmd = "chromium --new-window";
                      }
                      {
                        key = "p";
                        desc = "New Incognito";
                        cmd = "chromium --incognito";
                      }
                    ];
                  }
                  {
                    key = "c";
                    desc = "chess.com";
                    submenu = [
                      {
                        key = "n";
                        desc = "New Window";
                        cmd = "brave --new-window https://chess.com";
                      }
                      {
                        key = "c";
                        desc = "Current window";
                        cmd = "brave https://chess.com";
                      }
                    ];
                  }
                  {
                    key = "p";
                    desc = "New Incognito";
                    cmd = "brave --incognito";
                  }
                  {
                    key = "d";
                    desc = "New Developer Window";
                    cmd = "brave --remote-debugging-port=9222 --user-data-dir=/tmp/brave-debug";
                  }
                ];
              }
              {
                key = "d";
                desc = "Dev";
                submenu = [
                  {
                    key = "g";
                    desc = "git";
                    submenu = [
                      {
                        key = "c";
                        desc = "Clone";
                        cmd = "$HOME/.bin/gclone -f wofi";
                      }
                      {
                        key = "r";
                        desc = "Review PR";
                        cmd = "$HOME/.bin/greview -f wofi";
                      }
                    ];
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
                    desc = "Shutdown";
                    cmd = "systemctl poweroff";
                  }
                  {
                    key = "r";
                    desc = "Reboot";
                    cmd = "systemctl reboot";
                  }
                ];
              }
              {
                key = "o";
                desc = "obsidian";
                submenu = [
                  {
                    key = "o";
                    desc = "open";
                    cmd = "obsidian";
                  }
                  {
                    key = "d";
                    desc = "daily";
                    cmd = "obsidian daily";
                  }
                ];
              }
              {
                key = "r";
                desc = "read a book";
                cmd = lib.getExe self.packages.${pkgs.stdenv.hostPlatform.system}.open-books;
              }
              {
                key = "n";
                desc = "networking";
                submenu = [
                  {
                    key = "n";
                    desc = "nmtui";
                    cmd = terminal.runApp {
                      cmd = "/usr/bin/env zsh -c \"wifitui\"";
                    };
                  }
                  {
                    key = "s";
                    desc = "status";
                    cmd = "eww open --toggle net_popup";
                  }
              {
                key = "v";
                desc = "vpn";
                submenu = [
                  {
                    key = "t";
                    desc = "tailscale";
                    submenu = [
                      {
                        key = "d";
                        desc = "down";
                        cmd = "tailscale down";
                      }
                      {
                        key = "u";
                        desc = "up";
                        cmd = "tailscale up";
                      }
                      {
                        key = "s";
                        desc = "status";
                        cmd = terminal.runApp {
                          keepOpen = true;
                          cmd = "/usr/bin/env zsh -c \"tailscale status\"";
                        };
                      }
                    ];
                  }
                ];
              }
            ];
          }
              {
                key = "s";
                desc = "Night mode";
                submenu = [
                  {
                    key = "n";
                    desc = "On (3500K)";
                    cmd = "hyprctl hyprsunset temperature 3500";
                  }
                  {
                    key = "d";
                    desc = "Deep Night (2500K + 80% gamma)";
                    cmd = "hyprctl hyprsunset temperature 2500 && hyprctl hyprsunset gamma 80";
                  }
                  {
                    key = "h";
                    desc = "Dimmer (-10% gamma)";
                    cmd = "hyprctl hyprsunset gamma -10%";
                    keep_open = true;
                  }
                  {
                    key = "l";
                    desc = "Brighter (+10% gamma)";
                    cmd = "hyprctl hyprsunset gamma +10%";
                    keep_open = true;
                  }
                ];
              }
              ];
        };
      };
    };
};
}
