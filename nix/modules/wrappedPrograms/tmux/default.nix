{
  inputs,
  self,
  lib,
  ...
}:
let
  mkTmux =
    {
      pkgs,
      sessionizer,
      gclone,
    }:
    let
      plugins = with pkgs.tmuxPlugins; [
        sensible
        catppuccin
        yank
        tmux-fzf
      ];

      conf = pkgs.replaceVars ./.config/tmux/tmux.conf {
        plugins = lib.concatMapStringsSep "\n" (plugin: "run-shell ${plugin.rtp}") plugins;
        sessionizer = lib.getExe sessionizer;
        gclone = lib.getExe gclone;
      };

      tools =
        [ pkgs.fzf ]
        ++ lib.optionals pkgs.stdenv.isLinux [
          pkgs.wl-clipboard
          pkgs.xclip
        ];
    in
    pkgs.symlinkJoin {
      name = "tmux-wrapped";
      paths = [ pkgs.tmux ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/tmux \
          --add-flags "-f ${conf}" \
          --run 'export TMUX_TMPDIR="''${TMUX_TMPDIR:-''${XDG_RUNTIME_DIR:-/tmp}}"' \
          --prefix PATH : $out/bin \
          --suffix PATH : ${lib.makeBinPath tools}
      '';
      meta.mainProgram = "tmux";
    };
in
{
  flake.modules.tmux =
    { pkgs, ... }:
    {
      home.packages = [ self.packages.${pkgs.stdenv.hostPlatform.system}.tmux ];
    };

  perSystem =
    { pkgs, self', ... }:
    {
      packages.tmux = mkTmux {
        inherit pkgs;
        sessionizer = self'.packages.sessionizer-bare;
        gclone = self'.packages.gclone;
      };

      apps.tmux = {
        type = "app";
        program = lib.getExe self'.packages.tmux;
      };
    };
}
