{ inputs, ... }: {
  flake.modules.rex = { pkgs, lib, ... }:
    let
      rexApp = pkgs.stdenvNoCC.mkDerivation rec {
        pname = "rex-app";
        version = "1.0.0-2275";

        src = pkgs.fetchurl {
          url = "https://dl.superlogical.com/public/rex-app/stable/Rex-${version}.dmg";
          hash = "sha256-bDkZ7sG1zKglqY/LvMSTadlmOuCRzz7IHbShTUCkbb0=";
        };

        nativeBuildInputs = [ pkgs._7zz ];
        sourceRoot = "Rex";
        unpackCmd = "7zz x -snld $curSrc";

        # Any modification to the bundle breaks its code signature.
        dontFixup = true;

        installPhase = ''
          mkdir -p $out/Applications
          cp -R Rex.app $out/Applications/
        '';

        meta = {
          homepage = "https://superlogical.com/rex";
          license = lib.licenses.unfree;
          platforms = [ "aarch64-darwin" ];
        };
      };
    in {
      imports = [ inputs.rex.homeManagerModules.default ];

      programs.rex = {
        enable = true;
        # ~/.ssh/config isn't home-manager managed; `rex terminfo setup` adds the guard there.
        sshGuard = false;
        config = ./.config/rex/init.lua;
      };

      home.packages = lib.optional pkgs.stdenv.hostPlatform.isDarwin rexApp;

      # Sparkle can't update an app in the read-only store; bump the dmg here instead.
      targets.darwin.defaults."com.superlogical.rex" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        SUEnableAutomaticChecks = false;
        SUAutomaticallyUpdate = false;
        # greview switches sessions via client actions.
        "rex.client.remoteControl" = true;
      };
    };
}
