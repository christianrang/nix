# nix/modules/wrappedPrograms/ghostty/default.nix
{
  inputs,
  self,
  lib,
  ...
}:
let
  mkGhostty =
    pkgs:
    let
      configDir = ./.;

      ghosttyWrapped = pkgs.symlinkJoin {
        name = "ghostty-wrapped";
        paths = [ pkgs.ghostty ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          # Copy your custom themes into Ghostty's resource themes directory so `theme = <name>` resolves automatically
          if [ -d "${configDir}/themes" ]; then
            mkdir -p $out/share/ghostty/themes
            cp -r ${configDir}/themes/* $out/share/ghostty/themes/
          fi

          wrapProgram $out/bin/ghostty \
            --add-flags "--config-file=${configDir}/config"
        '';
        meta.mainProgram = "ghostty";
        passthru = {
          runApp =
            {
              cmd,
              title ? null,
              class ? null,
              workingDir ? null,
              keepOpen ? false,
            }:
            lib.concatStringsSep " " (
              [ (lib.getExe ghosttyWrapped) ]
              ++ lib.optionals keepOpen [ "--wait-after-command=true" ]
              ++ lib.optionals (title != null) [ "--title=${lib.escapeShellArg title}" ]
              ++ lib.optionals (class != null) [ "--class=${lib.escapeShellArg class}" ]
              ++ lib.optionals (workingDir != null) [ "--working-directory=${lib.escapeShellArg workingDir}" ]
              ++ [ "-e ${cmd}" ]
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
              runtimeInputs = [ ghosttyWrapped ] ++ runtimeInputs;
              text = ''
                exec ${ghosttyWrapped.passthru.runApp {
                  inherit cmd title class workingDir keepOpen;
                }}
              '';
            };
        };
      };
    in
    ghosttyWrapped;
in
{
  flake.modules.ghostty =
    { pkgs, ... }:
    {
      home.packages = lib.optional pkgs.stdenv.hostPlatform.isLinux (mkGhostty pkgs);
    };

  perSystem =
    { pkgs, self', ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      packages.ghostty = mkGhostty pkgs;

      apps.ghostty = {
        type = "app";
        program = lib.getExe self'.packages.ghostty;
      };
    };
}

