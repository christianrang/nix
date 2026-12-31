{ lib, self, ... }: {
  flake.modules.desktop = { pkgs, config, ... }: {
    imports = [
      self.modules.catppuccinCursor
      self.modules.alacritty
      self.modules.ghostty
      self.modules.eww
      self.modules.hyprlandModule
      self.modules.niriModule
      self.modules.braveModule
      self.modules.chromiumModule
      self.modules.zathura
      self.modules.openBooks
      self.modules.wlrWhichKey
      self.modules.homeManager.noctalia
    ];

    options = {
      desktopConfig.windowManager = lib.mkOption {
        type = lib.types.enum [
          "hyprland"
          "niri"
        ];
        default = "hyprland";
      };
    };

    config = lib.mkMerge [
      {
        # greview calls this when it is launched from a hotkey.
        home.packages = [
          (config.custom.terminal.wrapApp {
            name = "greview-terminal";
            cmd = ''/usr/bin/env zsh -ic "${
              self.packages.${pkgs.stdenv.hostPlatform.system}.sessionizer
            }/bin/sessionizer '$1'"'';
          })
        ];
      }
      (lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
        lib.mkMerge [
          {
            home.packages = with pkgs; [
              # Darwin's spotify fetches from web.archive.org, which rate-limits builds.
              spotify
              anki
              libnotify
            ];
          }
          (lib.mkIf (config.desktopConfig.windowManager == "hyprland") {
            hyprlandModule.enable = true;
          })
          (lib.mkIf (config.desktopConfig.windowManager == "niri") {
            niriModule.enable = true;
          })
        ]
      ))
    ];
  };
}
