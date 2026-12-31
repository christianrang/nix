{ self, lib, ... }: {
  flake.modules.herdr =
    { pkgs, ... }:
    let
      scripts = self.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      home.packages = with pkgs; [ herdr ];

      home.file.".config/herdr/config.toml".source = pkgs.replaceVars ./.config/herdr/config.toml {
        sessionizer = lib.getExe scripts.sessionizer;
        gclone = lib.getExe scripts.gclone;
      };
    };
}
