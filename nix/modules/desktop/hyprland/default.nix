{ lib, self, ... }: {
  flake.nixosModules.hyprland = { pkgs, ... }: {
    programs.hyprland.enable = true;

    programs.hyprlock.enable = true;

    # hyprland.lua starts hypridle; the service would also run under Plasma.
    services.hypridle.enable = lib.mkForce false;

    security.polkit.enable = true;

    # No wantedBy: hyprland.lua starts it, so it stays out of Plasma and GNOME.
    systemd.user.services.hypr-polkit-agent = {
      description = "Polkit authentication agent for Hyprland";
      serviceConfig = {
        ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
        Restart = "on-failure";
        RestartSec = 3;
      };
    };

    environment.systemPackages = with pkgs; [
      kitty
      grim
      slurp
      swappy
      wl-clipboard
    ];
  };

  flake.modules.hyprlandModule =
    { pkgs, config, ... }:
    let
      terminal = config.custom.terminal;
    in
    {
      options = {
        hyprlandModule.enable = lib.mkEnableOption "Enable Hyprland Module";
        hyprlandModule.suspendOnIdle = lib.mkEnableOption "suspend after 10 idle minutes";
        hyprlandModule.monitors = lib.mkOption {
          type = lib.types.path;
          default = pkgs.writeText "monitors.lua" "";
          description = "Lua file with this host's monitor rules.";
        };
        hyprlandModule.noctalia = lib.mkOption {
          type = lib.types.path;
          default = pkgs.writeText "noctalia.lua" "";
          description = "Lua file with noctalia startup.";
        };
      };

      config = lib.mkIf config.hyprlandModule.enable {
        home.packages = with pkgs; [
          hyprsunset
          hyprlock
          hypridle
          hyprpaper
          self.packages.${pkgs.stdenv.hostPlatform.system}.wofi
          mako
          hyprland
        ];

        custom.whichKey.menu =
          let
            hyprctl = lib.getExe' pkgs.hyprland "hyprctl";
          in
          {
            p.submenu.l = {
              desc = "Lock";
              cmd = lib.getExe pkgs.hyprlock;
            };
            s.submenu = {
              n = {
                desc = "On (3500K)";
                cmd = "${hyprctl} hyprsunset temperature 3500";
              };
              d = {
                desc = "Deep Night (2500K + 80% gamma)";
                cmd = "${hyprctl} hyprsunset temperature 2500 && ${hyprctl} hyprsunset gamma 80";
              };
              h = {
                desc = "Dimmer (-10% gamma)";
                cmd = "${hyprctl} hyprsunset gamma -10%";
                keepOpen = true;
              };
              l = {
                desc = "Brighter (+10% gamma)";
                cmd = "${hyprctl} hyprsunset gamma +10%";
                keepOpen = true;
              };
            };
          };

        xdg.configFile."hypr" = {
          source = ./.config/hypr;
          recursive = true;
        };
        home.file."Pictures/wallpapers/catppuccin-sakura_tree.png".source =
          ./wallpapers/catppuccin-sakura_tree.png;
        xdg.configFile."hypr/config/monitors.lua".source = config.hyprlandModule.monitors;
        xdg.configFile."hypr/config/noctalia.lua".source = config.hyprlandModule.noctalia;
        xdg.configFile."hypr/config/terminal.lua".text = ''
          return ${
            lib.generators.toLua { } {
              tmux = terminal.runApp {
                cmd = ''/usr/bin/env zsh -c "tmux new-session -s $USER || tmux a"'';
              };
              plain = lib.getExe terminal;
            }
          }
        '';
        xdg.configFile."hypr/config/programs.lua".text = ''
          return ${
            lib.generators.toLua { } {
              openBooks = lib.getExe self.packages.${pkgs.stdenv.hostPlatform.system}.open-books;
            }
          }
        '';
        xdg.configFile."hypr/hypridle-suspend.conf".text =
          lib.optionalString config.hyprlandModule.suspendOnIdle ''
            listener {
                timeout = 600
                on-timeout = systemctl suspend
            }
          '';
      };
    };
}
