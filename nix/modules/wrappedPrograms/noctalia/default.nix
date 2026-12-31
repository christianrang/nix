{ ... }: {
  flake.modules.nixos.noctalia = { ... }: {
    programs.noctalia.recommendedServices.enable = true;
  };

  flake.modules.homeManager.noctalia =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      cfg = config.programs.noctalia;
      noctalia = lib.getExe cfg.package;
    in
    {
      programs.noctalia.enable = true;

      custom.whichKey.menu = lib.mkIf (pkgs.stdenv.hostPlatform.isLinux && cfg.enable) {
        N.submenu.p = {
          desc = "panels";
          submenu = {
            c = {
              desc = "clipboard";
              cmd = "${noctalia} msg panel-toggle clipboard";
            };
            C = {
              desc = "control-center";
              cmd = "${noctalia} msg panel-toggle control-center";
            };
          };
        };
      };
    };

  perSystem = { ... }: { };
}
