{ self, inputs, ... }: {

  # This is your system configuration entry-point
  flake.nixosConfigurations.framework = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.frameworkModule
      self.nixosModules.myHomeManager
    ];
  };

  # This is your configuration.nix, a place where you configure your system
  # You can place it in a separate file.
  flake.nixosModules.frameworkModule = { pkgs, ... }: {
    home-manager.users.crang = {
      imports = [ self.homeModules.crangModule ];
      hyprlandModule.monitors = ./hyprland/monitors.lua;
      hyprlandModule.noctalia = ./hyprland/noctalia.lua;
      hyprlandModule.suspendOnIdle = true;
    };

    imports = [
      self.nixosModules.myMachineHardware
      self.nixosModules.hyprland
    ];

    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    services.avahi = {
      nssmdns4 = true;
      enable = true;
      publish = {
        enable = true;
        userServices = true;
        domain = true;
      };
    };

    # Fingerprint stuff
    services.fprintd.enable = true;
    security.pam.services.sudo.fprintAuth = true;
    security.pam.services.login.fprintAuth = true;

    # ── Bootloader ──────────────────────────────────────────────────────────────
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # ── Networking ───────────────────────────────────────────────────────────────
    networking.hostName = "framework";
    networking.networkmanager.enable = true;

    # ── Locale / Time ────────────────────────────────────────────────────────────
    time.timeZone = "America/New_York";
    i18n.defaultLocale = "en_US.UTF-8";

    # ── Graphics ─────────────────────────────────────────────────────────────────
    hardware.graphics = {
      enable = true;
    };

    hardware.bluetooth = {
      enable = true;
      powerOnBoot = false;
    };

    # ── Display Manager ──────────────────────────────────────────────────────────
    # greetd + tuigreet is lightweight and Wayland-native
    services.greetd = {
      enable = true;
      settings = {
        default_session = {
          command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd 'start-hyprland'";
          user = "greeter";
        };
      };
    };

    # ── Sound (PipeWire) ─────────────────────────────────────────────────────────
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };

    programs.zsh.enable = true;

    # Define a user account. Don't forget to set a password with ‘passwd’.
    users.users.crang = {
      isNormalUser = true;
      shell = pkgs.zsh;
      description = "crang";
      extraGroups = [
        "networkmanager"
        "wheel"
        "video"
        "docker"
      ];
      packages = with pkgs; [
        nerd-fonts.hack
        mpd
        brightnessctl
      ];
    };

    # ── System Packages ──────────────────────────────────────────────────────────
    environment.systemPackages = with pkgs; [
      # Wayland essentials
      wayland
      wayland-utils
      xwayland

      # Desktop extras
      waybar # status bar

      # Utilities
      brightnessctl # backlight control
      playerctl # media keys
      networkmanagerapplet

      # Fonts
      noto-fonts
      noto-fonts-color-emoji
      font-awesome

      libimobiledevice
      ifuse # optional, to mount using 'ifuse'

      inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    programs.noctalia = {
        enable = true;

        # Enables NetworkManager, Bluetooth, UPower, and a power profile service.
        recommendedServices.enable = true;
    };

    services.usbmuxd.enable = true;

    programs._1password.enable = true;

    programs._1password-gui = {
      enable = true;
      polkitPolicyOwners = [ "crang" ];
    };

    services.tailscale = {
      enable = true;
    };

    # networking.wg-quick.interfaces.wg0 = {
    #   configFile = "/etc/nixos/modules/wireguard/cj-home.conf";
    # };

    # ── Fonts ─────────────────────────────────────────────────────────────────────
    fonts.fontconfig.enable = true;

    # ── Miscellaneous ─────────────────────────────────────────────────────────────
    nixpkgs.config.allowUnfree = true;

    virtualisation.docker.enable = true;

    system.stateVersion = "24.11"; # do not change after first install
  };
}
