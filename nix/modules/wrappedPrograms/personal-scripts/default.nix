{ inputs, self, ... }: {
  flake.modules.personal-scripts = { pkgs, lib, ... }: {
    home.packages = with pkgs; [
        fd
    ] ++ lib.optional stdenv.hostPlatform.isDarwin choose-gui;
    home.file = {
      ".bin/gclone".source = ./scripts/gclone;
      ".bin/greview".source = ./scripts/greview;
      ".bin/tmux-sessionizer".source = ./scripts/tmux-sessionizer;
    };
  };

  perSystem = { pkgs, ... }: {
    apps.personal-scripts = {
      type = "app";
      program = "${pkgs.writeShellScript "zsh" ''
        mkdir -p ~/.bin
        ln -sf ${./scripts} "$HOME/.bin"
      ''}";
    };
  };
}
