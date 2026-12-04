{ ... }: {
  flake.modules.herdr = { pkgs, ... }: {
    home.packages = with pkgs; [ herdr ];

    home.file = { ".config/herdr/config.toml".source = ./.config/herdr/config.toml; };
  };
}
