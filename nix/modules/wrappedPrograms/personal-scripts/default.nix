{
  inputs,
  self,
  lib,
  ...
}:
let
  mkScripts =
    {
      pkgs,
      git,
      jujutsu,
      wofi,
      tmux ? null,
    }:
    let
      mkScript =
        {
          name,
          deps,
          postInstall ? "",
        }:
        pkgs.stdenvNoCC.mkDerivation {
          pname = name;
          version = "0";
          dontUnpack = true;
          nativeBuildInputs = [ pkgs.makeWrapper ];
          installPhase = ''
            install -Dm755 ${./scripts + "/${name}"} $out/bin/${name}
            patchShebangs $out/bin/${name}
            ${postInstall}
            wrapProgram $out/bin/${name} --prefix PATH : ${lib.makeBinPath deps}
          '';
          meta.mainProgram = name;
        };

      linux = lib.optionals pkgs.stdenv.isLinux [
        pkgs.libnotify
        wofi
      ];
      darwin = lib.optional pkgs.stdenv.isDarwin pkgs.choose-gui;

      sessionizer-pick = mkScript {
        name = "sessionizer-pick";
        deps =
          (with pkgs; [
            fd
            fzf
            ripgrep
          ])
          ++ [
            git
            jujutsu
          ];
      };

      mkSessionizer =
        extraDeps:
        mkScript {
          name = "sessionizer";
          deps = [
            pkgs.jq
            sessionizer-pick
          ]
          ++ extraDeps;
        };

      sessionizer = mkSessionizer [ tmux ];

      # tmux's own config calls this one. The tmux wrapper puts itself on PATH,
      # and wrapping tmux here would make the two packages depend on each other.
      sessionizer-bare = mkSessionizer [ ];

      gclone = mkScript {
        name = "gclone";
        deps =
          with pkgs;
          [
            fzf
            gh
            gum
            jq
          ]
          ++ [
            git
            jujutsu
          ]
          ++ linux
          ++ darwin;
      };

      greview = mkScript {
        name = "greview";
        deps =
          with pkgs;
          [
            fd
            fzf
            gh
            gum
          ]
          ++ [
            git
            jujutsu
          ]
          ++ lib.optional pkgs.stdenv.isLinux pkgs.util-linux
          ++ linux
          ++ darwin;
        postInstall = ''
          substituteInPlace $out/bin/greview \
            --replace-fail '~/.bin/sessionizer' '${sessionizer}/bin/sessionizer'
        '';
      };

      gprs = mkScript {
        name = "gprs";
        deps =
          with pkgs;
          [
            fzf
            gh
            jq
          ]
          ++ lib.optionals pkgs.stdenv.isLinux [
            pkgs.util-linux
            pkgs.xdg-utils
          ];
      };
    in
    {
      inherit
        gprs
        sessionizer
        sessionizer-bare
        sessionizer-pick
        gclone
        greview
        ;
    };

  names = [
    "gclone"
    "gprs"
    "greview"
    "sessionizer"
    "sessionizer-pick"
  ];
in
{
  flake.modules.personal-scripts =
    { pkgs, config, ... }:
    let
      terminal = config.custom.terminal;
      scripts = mkScripts {
        inherit pkgs;
        git = self.packages.${pkgs.stdenv.hostPlatform.system}.git;
        jujutsu = self.packages.${pkgs.stdenv.hostPlatform.system}.jujutsu;
        tmux = self.packages.${pkgs.stdenv.hostPlatform.system}.tmux;
        wofi = self.packages.${pkgs.stdenv.hostPlatform.system}.wofi;
      };
    in
    {
      custom.whichKey.menu = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        d.submenu.g = {
          desc = "git";
          submenu = {
            c = {
              desc = "Clone";
              cmd = "${lib.getExe scripts.gclone} -f wofi";
            };
            r = {
              desc = "Review PR";
              cmd = "${lib.getExe scripts.greview} -f wofi";
            };
            u = {
              desc = "Update Cache";
              cmd = "${lib.getExe scripts.gclone} update-cache";
            };
            p = {
              desc = "My PRs";
              cmd = "${
                terminal.runApp {
                  cmd = lib.getExe scripts.gprs;
                  title = "gprs";
                }
              } >/dev/null 2>&1 </dev/null &";
            };
          };
        };
      };

      home.packages = [
        pkgs.fd
      ]
      ++ lib.optional pkgs.stdenv.hostPlatform.isDarwin pkgs.choose-gui
      ++ map (name: scripts.${name}) names;
    };

  perSystem =
    { pkgs, self', ... }:
    let
      scripts = mkScripts {
        inherit pkgs;
        git = self'.packages.git;
        jujutsu = self'.packages.jujutsu;
        tmux = self'.packages.tmux;
        wofi = self'.packages.wofi;
      };
    in
    {
      packages = {
        inherit (scripts)
          gclone
          gprs
          greview
          sessionizer
          sessionizer-bare
          sessionizer-pick
          ;
      };

      apps = lib.genAttrs names (name: {
        type = "app";
        program = lib.getExe scripts.${name};
      });
    };
}
