{
  self,
  inputs,
  pkgs,
  lib,
  ...
}:
let
  theme_catppuccin-mocha = "catppuccin-mocha";
  theme = theme_catppuccin-mocha;
  homeDirectory = "/home/crang";
in
{

  # This is your standalone home-manager configuration, meant to be used on non-nixos machines
  # with the home-manager command
  flake.homeConfigurations.crang = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {
      system = "x86_64-linux";
      config.allowUnfree = true;
    };
    modules = [
      self.homeModules.crangModule
      {
        home.username = "crang";
        home.homeDirectory = "/home/crang";
      }
    ];
  };

  # This is your home.nix, your module where you configure home-manager
  # It's imported both in standalone configuration above, and in your nixos configuration
  flake.homeModules.crangModule = { pkgs, ... }: {
    imports = [
      self.modules.shell
      self.modules.desktop
      self.modules.jujutsu
    ];

    # desktopConfig.windowManager = "niri";
    # custom.terminal = self.packages.${pkgs.stdenv.hostPlatform.system}.alacritty;

    home.username = "crang";
    home.homeDirectory = homeDirectory;

    # This value determines the Home Manager release that your configuration is
    # compatible with. This helps avoid breakage when a new Home Manager release
    # introduces backwards incompatible changes.
    #
    # You should not change this value, even if you update Home Manager. If you do
    # want to update the value, then make sure to first check the Home Manager
    # release notes.
    home.stateVersion = "25.05"; # Please read the comment before changing.

    home.packages =
      with pkgs;
      [
        obsidian
        socat

        devenv
        direnv

        nodejs
      ]
      ++ (lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        alsa-utils
        acpi
        brightnessctl

        playerctl
        signal-desktop
        discord
        zathura

        openhue-cli
      ]);

    # TODO: This should be only on linux
    home.sessionVariables = {
      NIXOS_OZONE_WL = "1";
    };

    programs.home-manager.enable = true;

    gtk.enable = true;
    gtk.theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };

    qt = {
      enable = true;
      platformTheme.name = "adwaita"; # Or "gtk3" to mirror GTK settings directly
      style = {
        name = "adwaita-dark";
        package = pkgs.adwaita-qt; # Explicitly pulls in the theme engines
      };
    };

    programs.go = {
      enable = true;
      env = {
        GOPRIVATE = [ "github.com/christianrang" ];
        GOPATH = "${homeDirectory}/progdev/go";
      };
    };
  };

}
