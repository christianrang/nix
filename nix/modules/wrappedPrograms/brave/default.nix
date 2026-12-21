{ ... }: {
  flake.modules.braveModule = { pkgs, lib, config, ... }: {
    options = {
      braveModule.theme = lib.mkOption {
        type = lib.types.enum [ "catppuccin-mocha" ];
        default = "catppuccin-mocha";
      };
      braveModule.installExtensions = lib.mkOption {
        type = lib.types.bool;
        default = true;
      };
    };

    config = {
      programs.brave = {
        enable = true;
        commandLineArgs = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          "--enable-features=TouchpadOverscrollHistoryNavigation"
        ];
        extensions = lib.optionals config.braveModule.installExtensions ([
          "aeblfdkhhhdcdjpifhhbdiojplfjncoa" # 1password
        ] ++ (lib.optionals (config.braveModule.theme == "catppuccin-mocha") [
          "bkkmolkhemgaeaeggcmfbghljjjoofoh" # Catppuccin
        ]));
      };

      xdg.configFile."BraveSoftware/Brave-Browser/WidevineCdm/latest-component-updated-widevine-cdm" =
        lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          text = builtins.toJSON {
            Path = "${pkgs.widevine-cdm}/share/google/chrome/WidevineCdm";
          };
        };
    };
  };

  perSystem = { ... }: { };
}
