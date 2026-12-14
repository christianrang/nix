{ lib, ... }: {
  # System half: login session, portal and PAM. Hosts import this.
  flake.nixosModules.hyprland = { pkgs, ... }: {
    programs.hyprland.enable = true;

    # Installs the PAM service hyprlock needs to accept your password.
    programs.hyprlock.enable = true;

    # programs.hyprlock also enables a hypridle user service, which would run
    # under Plasma too. hyprland.lua already starts hypridle itself.
    services.hypridle.enable = lib.mkForce false;

    # Terminal bound in Hyprland's default config.
    environment.systemPackages = [ pkgs.kitty ];
  };

  # User half: Hyprland tools, enabled through desktopConfig.windowManager.
  flake.modules.hyprlandModule = { pkgs, config, ... }: {
    options = {
      hyprlandModule.enable = lib.mkEnableOption "Enable Hyprland Module";
      hyprlandModule.monitors = lib.mkOption {
        type = lib.types.path;
        default = pkgs.writeText "monitors.lua" "";
        description = "Lua file with this host's monitor rules.";
      };
    };

    config = lib.mkIf config.hyprlandModule.enable {
      home.packages = with pkgs; [
        hyprsunset
        hyprlock
        hypridle
        hyprpaper
        wofi
        mako
        hyprland
      ];

      # recursive keeps ~/.config/hypr a real, writable directory.
      xdg.configFile."hypr" = {
        source = ./.config/hypr;
        recursive = true;
      };
      xdg.configFile."hypr/config/monitors.lua".source = config.hyprlandModule.monitors;
    };
  };
}
