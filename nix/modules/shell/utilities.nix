{ ... }: {
  flake.modules.utilities = { pkgs, lib, ... }: {
    home.packages = with pkgs;
      [ gh stow rclone mods gum unzip jless herdr ]
      ++ (lib.optionals pkgs.stdenv.hostPlatform.isLinux [ kubernetes ]);
  };
}
