{ self, lib, ... }:
let
  mkGit =
    pkgs:
    pkgs.symlinkJoin {
      name = "git-wrapped";
      paths = [ pkgs.git ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/git \
          --set-default GIT_CONFIG_SYSTEM ${./.gitconfig} \
          --suffix PATH : ${
            lib.makeBinPath [
              pkgs.git-lfs
              pkgs.openssh
            ]
          }
      '';
      meta.mainProgram = "git";
    };
in
{
  flake.modules.git =
    { pkgs, ... }:
    {
      home.packages = [ (mkGit pkgs) ];
    };

  perSystem =
    { pkgs, ... }:
    let
      git = mkGit pkgs;
    in
    {
      packages.git = git;

      apps.git = {
        type = "app";
        program = lib.getExe git;
      };
    };
}
