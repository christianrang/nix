{ lib, ... }:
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
            menu = config.custom.whichKey.rendered;
          };
        };

        # Entries whose program has no module of its own yet.
        custom.whichKey.menu = {
          l.submenu.s = {
            desc = "scenes";
            submenu = {
              h = {
                desc = "high";
                cmd = "openhue set scene high";
              };
              f = {
                desc = "Find scene";
                cmd = " openhue set scene \"`openhue get scene --json | jq -r '.[].Name' | sort | uniq | wofi --matching fuzzy -d --insensitive`\"";
              };
            };
          };

          m.submenu = {
            d = {
              desc = "discord";
              cmd = "discord";
            };
            s = {
              desc = "signal";
              cmd = "signal-desktop";
            };
          };

          p.submenu = {
            s = {
              desc = "Shutdown";
              cmd = "systemctl poweroff";
            };
            r = {
              desc = "Reboot";
              cmd = "systemctl reboot";
            };
          };

          o.submenu = {
            o = {
              desc = "open";
              cmd = "obsidian";
            };
            d = {
              desc = "daily";
              cmd = "obsidian daily";
            };
          };

          n.submenu.v = {
            desc = "vpn";
            submenu.t = {
              desc = "tailscale";
              submenu = {
                d = {
                  desc = "down";
                  cmd = "tailscale down";
                };
                u = {
                  desc = "up";
                  cmd = "tailscale up";
                };
                s = {
                  desc = "status";
                  cmd = terminal.runApp {
                    keepOpen = true;
                    cmd = "/usr/bin/env zsh -c \"tailscale status\"";
                  };
                };
              };
            };
          };
        };
      };
    };
}
