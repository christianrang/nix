{ lib, ... }: {
  flake.nixosModules.hyprland = { pkgs, ... }: {
    programs.hyprland.enable = true;

    programs.hyprlock.enable = true;

    # hyprland.lua starts hypridle; the service would also run under Plasma.
    services.hypridle.enable = lib.mkForce false;

    environment.systemPackages = [ pkgs.kitty ];
  };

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

      xdg.configFile."hypr" = {
        source = ./.config/hypr;
        recursive = true;
      };
      xdg.configFile."hypr/config/monitors.lua".source = config.hyprlandModule.monitors;
    };
  };
}
