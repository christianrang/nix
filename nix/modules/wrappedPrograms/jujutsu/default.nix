{ self, lib, ... }:
let
  mkJujutsu =
    { pkgs, git }:
    pkgs.symlinkJoin {
      name = "jujutsu-wrapped";
      paths = [ pkgs.jujutsu ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      # jj shells out to git for fetch/push.
      postBuild = ''
        wrapProgram $out/bin/jj \
          --set-default JJ_CONFIG ${./config.toml} \
          --suffix PATH : ${lib.makeBinPath [ git ]}
      '';
      meta.mainProgram = "jj";
    };
in
{
  flake.modules.jujutsu =
    { pkgs, ... }:
    {
      home.packages = [
        (mkJujutsu {
          inherit pkgs;
          git = self.packages.${pkgs.stdenv.hostPlatform.system}.git;
        })
      ];
    };

  perSystem =
    { pkgs, self', ... }:
    let
      jujutsu = mkJujutsu {
        inherit pkgs;
        git = self'.packages.git;
      };
    in
    {
      packages.jujutsu = jujutsu;

      apps.jujutsu = {
        type = "app";
        program = lib.getExe jujutsu;
      };
    };
}
