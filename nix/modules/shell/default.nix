{ self, ... }: {
  flake.modules.shell = { pkgs, ... }: {
    home.packages = with pkgs; [
      bat
      jq
      tealdeer
      ripgrep
      nh
    ];

    imports = [
      self.modules.neovim
      self.modules.personal-scripts
      self.modules.tmux
      self.modules.wifitui
      self.modules.herdr
      self.modules.zsh
      self.modules.git
      self.modules.terminal
      self.modules.whichKey
      self.modules.utilities
      self.modules.pass
    ];
  };
}
