{ lib, ... }:
let
  mkZathura =
    pkgs:
    pkgs.symlinkJoin {
      name = "zathura-wrapped";
      paths = [ pkgs.zathura ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/zathura \
          --add-flags "--config-dir=${./.config/zathura}"
      '';
      meta.mainProgram = "zathura";
    };
in
{
  flake.modules.zathura =
    { pkgs, ... }:
    {
      home.packages = lib.optional pkgs.stdenv.hostPlatform.isLinux (mkZathura pkgs);
    };

  perSystem =
    { pkgs, self', ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      packages.zathura = mkZathura pkgs;

      apps.zathura = {
        type = "app";
        program = lib.getExe self'.packages.zathura;
      };
    };
}
