{ inputs, self, ... }: {
  flake.modules.eww = { pkgs, lib, config, ... }: lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    home.packages = [ pkgs.eww pkgs.jq ];

    xdg.configFile."eww" = {
      source = ./.config/eww;
      recursive = true;
    };

    # Not managed by home-manager so change-system-theme can repoint it.
    home.activation.ewwTheme = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      theme=${config.xdg.configHome}/eww/themes/theme.scss
      [ -e "$theme" ] || run ln -sfn catppuccin-mocha.scss "$theme"
    '';
  };

  perSystem = { ... }: { };
}
