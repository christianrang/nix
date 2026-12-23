{
  inputs,
  self,
  lib,
  ...
}:
let
  mkZsh =
    pkgs:
    let
      custom = pkgs.runCommand "zsh-custom" { } ''
        mkdir -p $out/plugins $out/themes
        ln -s ${pkgs.zsh-autosuggestions}/share/zsh/plugins/zsh-autosuggestions $out/plugins/zsh-autosuggestions
        ln -s ${pkgs.zsh-powerlevel10k}/share/zsh/themes/powerlevel10k $out/themes/powerlevel10k
      '';

      zshrc = pkgs.replaceVars ./.zshrc {
        ohmyzsh = "${pkgs.oh-my-zsh}/share/oh-my-zsh";
        zshCustom = custom;
        p10kConfig = "${./.p10k.zsh}";
      };

      zdotdir = pkgs.linkFarm "zdotdir" [
        {
          name = ".zshrc";
          path = zshrc;
        }
      ];
    in
    {
      inherit zshrc;
      package = pkgs.symlinkJoin {
        name = "zsh-wrapped";
        paths = [ pkgs.zsh ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/zsh \
            --set ZDOTDIR ${zdotdir} \
            --suffix PATH : ${lib.makeBinPath [ pkgs.fzf ]}
        '';
        meta.mainProgram = "zsh";
      };
    };
in
{
  flake.modules.zsh =
    { pkgs, ... }:
    let
      zsh = mkZsh pkgs;
    in
    {
      home.packages = [
        zsh.package
        pkgs.fzf
      ];

      home.file.".zshrc".source = zsh.zshrc;
    };

  perSystem =
    { pkgs, ... }:
    let
      zsh = mkZsh pkgs;
    in
    {
      packages.zsh = zsh.package;

      apps.zsh = {
        type = "app";
        program = lib.getExe zsh.package;
      };
    };
}
