{
  self,
  lib,
  ...
}:
let
  mkAlacritty =
    pkgs:
    let
      configDir = ./.config/alacritty;

      # alacritty.toml imports ~/.config/alacritty/themes/theme.toml so the
      # theme can change at runtime. It is copied (not linked) so alacritty's
      # file watcher sees the change and reloads.
      setTheme = pkgs.writeShellScriptBin "alacritty-theme" ''
        set -eu
        export PATH=${lib.makeBinPath [ pkgs.coreutils ]}
        name=''${1:?usage: alacritty-theme <name>}
        src=${configDir}/themes/$name.toml
        if [ ! -f "$src" ]; then
          echo "alacritty-theme: unknown theme '$name'" >&2
          for f in ${configDir}/themes/*.toml; do basename "$f" .toml; done >&2
          exit 1
        fi
        dest="$HOME/.config/alacritty/themes/theme.toml"
        install -Dm644 "$src" "$dest.tmp"
        mv -f "$dest.tmp" "$dest"
      '';

      # Keeps the system fonts and adds Hack, so the package renders on a
      # machine that doesn't have it installed. macOS doesn't use fontconfig.
      fontsConf = pkgs.writeText "alacritty-fonts.conf" ''
        <?xml version="1.0"?>
        <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
        <fontconfig>
          <include ignore_missing="yes">/etc/fonts/fonts.conf</include>
          <dir>${pkgs.nerd-fonts.hack}/share/fonts</dir>
        </fontconfig>
      '';

      alacrittyWrapped = pkgs.symlinkJoin {
        name = "alacritty-wrapped";
        paths = [
          pkgs.alacritty
          setTheme
        ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/alacritty \
            --run '[ -e "$HOME/.config/alacritty/themes/theme.toml" ] || ${lib.getExe setTheme} catppuccin-mocha' \
            --add-flags "--config-file ${configDir}/alacritty.toml" \
            ${lib.optionalString pkgs.stdenv.hostPlatform.isLinux "--set-default FONTCONFIG_FILE ${fontsConf}"}
        '';
        meta.mainProgram = "alacritty";
        passthru = {
          inherit setTheme configDir;

          runApp =
            {
              cmd,
              title ? null,
              class ? null,
              workingDir ? null,
              keepOpen ? false,
            }:
            lib.concatStringsSep " " (
              [ (lib.getExe alacrittyWrapped) ]
              ++ lib.optionals keepOpen [ "--hold" ]
              ++ lib.optionals (title != null) [ "--title=${lib.escapeShellArg title}" ]
              ++ lib.optionals (class != null) [ "--class=${lib.escapeShellArg class}" ]
              ++ lib.optionals (workingDir != null) [
                "--working-directory=${lib.escapeShellArg workingDir}"
              ]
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
              runtimeInputs = [ alacrittyWrapped ] ++ runtimeInputs;
              text = ''
                exec ${
                  alacrittyWrapped.passthru.runApp {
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
    alacrittyWrapped;
in
{
  flake.modules.alacritty =
    { pkgs, lib, ... }:
    let
      alacritty = mkAlacritty pkgs;
      isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
    in
    {
      home.packages = [
        alacritty
        pkgs.nerd-fonts.hack
      ];

      # Alacritty.app is launched without the wrapper, so it reads the default config path.
      xdg.configFile."alacritty/alacritty.toml" = lib.mkIf isDarwin {
        source = "${alacritty.configDir}/alacritty.toml";
      };

      home.activation.alacrittyTheme = lib.mkIf isDarwin (
        lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          [ -e "$HOME/.config/alacritty/themes/theme.toml" ] \
            || run ${lib.getExe alacritty.setTheme} catppuccin-mocha
        ''
      );
    };

  perSystem =
    { pkgs, self', ... }:
    {
      packages.alacritty = mkAlacritty pkgs;

      apps.alacritty = {
        type = "app";
        program = lib.getExe self'.packages.alacritty;
      };
    };
}
