{
  inputs,
  self,
  lib,
  ...
}:
{
  flake.modules.neovim = { pkgs, config, ... }: {
    options = {
      enable = lib.mkEnableOption "neovim";
      languages = {
        lua = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Install Lua language server and formatter";
        };
        nix = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Install Nix language server and formatter";
        };
        rust = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Install rust language server";
        };
        python = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Install python debugger";
        };
      };
    };

    config = {
      home.packages =
        with pkgs;
        [
          postgresql
          neovim
          ripgrep
          claude-code
        ]
        ++ lib.optionals config.languages.lua [
          lua-language-server
          stylua
        ]
        ++ lib.optionals config.languages.nix [ nixd ]
        ++ lib.optionals config.languages.rust [
          rust-analyzer
          rustc
        ]
        ++ lib.optionals config.languages.python [
          (python313.withPackages (python-pkgs: [ python-pkgs.debugpy ]))
        ];

      home.file = {
        ".config/nvim/" = {
          enable = true;
          source = ./.config/nvim;
          recursive = true;
        };
      };

      home.sessionVariables = {
        EDITOR = "nvim";
        # nixpkgs wrapper defaults this to "system", which ignores NODE_EXTRA_CA_CERTS and
        # breaks TLS through the corporate proxy. Empty restores the upstream default.
        CLAUDE_CODE_CERT_STORE = "";
      };
    };
  };

  perSystem = { pkgs, self', ... }: {
    apps.neovim = {
      type = "app";
      program = "${pkgs.writeShellScript "neovim" ''
        mkdir -p "$HOME/.config"
        ln -sf ${./.config/nvim} "$HOME/.config/nvim"
        exec ${pkgs.lib.getExe pkgs.neovim} "$@"
      ''}";
    };
  };
}
