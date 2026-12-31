{
  inputs,
  self,
  lib,
  ...
}:
let
  mkRex =
    {
      pkgs,
      sessionizer-pick,
      gclone,
    }:
    let
      configFile = pkgs.replaceVars ./.config/rex/init.lua {
        sessionizerPick = lib.getExe sessionizer-pick;
        gclone = lib.getExe gclone;
      };

      rexWrapped = pkgs.symlinkJoin {
        name = "rex-wrapped";
        paths = [ inputs.rex.packages.${pkgs.stdenv.hostPlatform.system}.rex ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        # Wrapping leaves the signed binary untouched, so macOS still runs it.
        postBuild = ''
          wrapProgram $out/bin/rex \
            --set-default REX_CONFIG "${configFile}"
        '';
        meta.mainProgram = "rex";
        passthru = {
          inherit configFile;

          # Rex has no window class, so `class` is accepted and ignored.
          runApp =
            {
              cmd,
              title ? null,
              class ? null,
              workingDir ? null,
              keepOpen ? false,
            }:
            lib.concatStringsSep " " (
              [ "${lib.getExe rexWrapped} run" ]
              ++ lib.optionals keepOpen [ "--keep-open" ]
              ++ lib.optionals (title != null) [ "--label=${lib.escapeShellArg title}" ]
              ++ lib.optionals (workingDir != null) [ "--cwd=${lib.escapeShellArg workingDir}" ]
              ++ [ "-- ${cmd}" ]
            );

          wrapApp =
            {
              name,
              cmd,
              runtimeInputs ? [ ],
              title ? null,
              class ? null,
              workingDir ? null,
              keepOpen ? false,
            }:
            pkgs.writeShellApplication {
              inherit name;
              runtimeInputs = [ rexWrapped ] ++ runtimeInputs;
              text = ''
                exec ${
                  rexWrapped.passthru.runApp {
                    inherit
                      cmd
                      title
                      class
                      workingDir
                      keepOpen
                      ;
                  }
                }
              '';
            };
        };
      };
    in
    rexWrapped;

  mkRexApp =
    pkgs:
    pkgs.stdenvNoCC.mkDerivation rec {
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
in
{
  flake.modules.rex =
    { pkgs, ... }:
    let
      scripts = self.packages.${pkgs.stdenv.hostPlatform.system};
      rex = mkRex {
        inherit pkgs;
        inherit (scripts) sessionizer-pick gclone;
      };
    in
    {
      imports = [ inputs.rex.homeManagerModules.default ];

      programs.rex = {
        enable = true;
        package = rex;
        # ~/.ssh/config isn't home-manager managed; `rex terminfo setup` adds the guard there.
        sshGuard = false;
        # The app-launched server doesn't see the wrapper's REX_CONFIG.
        config = rex.configFile;
      };

      # The server outlives the app and doesn't watch its config.
      xdg.configFile."rex/init.lua".onChange = ''
        ${lib.getExe rex} config reload --autostart=false \
          || echo "rex: config not reloaded (is the server running?)" >&2
      '';

      home.packages = lib.optional pkgs.stdenv.hostPlatform.isDarwin (mkRexApp pkgs);

      # Sparkle can't update an app in the read-only store; bump the dmg here instead.
      targets.darwin.defaults."com.superlogical.rex" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        SUEnableAutomaticChecks = false;
        SUAutomaticallyUpdate = false;
        # greview switches sessions via client actions.
        "rex.client.remoteControl" = true;
      };
    };

  perSystem =
    { pkgs, self', ... }:
    {
      packages.rex = mkRex {
        inherit pkgs;
        inherit (self'.packages) sessionizer-pick gclone;
      };

      apps.rex = {
        type = "app";
        program = lib.getExe self'.packages.rex;
      };
    };
}
