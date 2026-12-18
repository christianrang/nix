{
  inputs,
  self,
  lib,
  ...
}:
let
  mkNeovim =
    pkgs: languages:
    let
      configDir = ./.config/nvim;

      bootstrap = pkgs.writeText "nvim-bootstrap.lua" ''
        local dir = vim.env.NVIM_CONFIG_DIR
        vim.g.nvim_config_dir = dir
        vim.opt.rtp:prepend(dir)
        dofile(dir .. '/init.lua')
      '';

      tools =
        with pkgs;
        [
          delve
          git
          gnumake
          prettierd
          ripgrep
          stdenv.cc
        ]
        ++ lib.optionals languages.lua [
          lua-language-server
          stylua
        ]
        ++ lib.optionals languages.nix [ nixd ]
        ++ lib.optionals languages.rust [
          rust-analyzer
          rustc
        ]
        ++ lib.optionals languages.python [
          (python313.withPackages (python-pkgs: [ python-pkgs.debugpy ]))
        ];
    in
    pkgs.symlinkJoin {
      name = "neovim-wrapped";
      paths = [ pkgs.neovim ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/nvim \
          --set-default NVIM_CONFIG_DIR ${configDir} \
          --add-flags "-u ${bootstrap}" \
          --suffix PATH : ${lib.makeBinPath tools}
      '';
      meta.mainProgram = "nvim";
    };
in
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
      home.packages = [
        (mkNeovim pkgs config.languages)
        pkgs.postgresql
        pkgs.claude-code
      ];

      home.sessionVariables = {
        EDITOR = "nvim";
        # nixpkgs wrapper defaults this to "system", which ignores NODE_EXTRA_CA_CERTS and
        # breaks TLS through the corporate proxy. Empty restores the upstream default.
        CLAUDE_CODE_CERT_STORE = "";
      };
    };
  };

  perSystem = { pkgs, self', ... }: {
    packages.neovim = mkNeovim pkgs {
      lua = true;
      nix = true;
      rust = true;
      python = true;
    };

    apps.neovim = {
      type = "app";
      program = lib.getExe self'.packages.neovim;
    };
  };
}
