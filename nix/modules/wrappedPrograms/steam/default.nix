{ self, lib, ... }:
let
  mkWofiSteam =
    { pkgs, wofi }:
    pkgs.writeShellApplication {
      name = "wofi-steam";
      runtimeInputs = [
        wofi
        pkgs.gawk
        pkgs.coreutils
      ];
      text = builtins.readFile ./wofi-steam.sh;
    };
in
{
  # Home Manager side: the game picker and its keybinds.
  flake.modules.steam =
    { pkgs, ... }:
    let
      wofiSteam = mkWofiSteam {
        inherit pkgs;
        wofi = self.packages.${pkgs.stdenv.hostPlatform.system}.wofi;
      };
    in
    {
      home.packages = [ wofiSteam ];

      custom.whichKey.menu.g.submenu.s = {
        desc = "Steam";
        submenu = {
          s = {
            desc = "Open Steam";
            cmd = "steam";
          };
          f = {
            desc = "Find game";
            cmd = lib.getExe wofiSteam;
          };
        };
      };
    };

  # NixOS side. Importing it also installs the Home Manager module.
  flake.nixosModules.steam =
    { pkgs, ... }:
    {
      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        gamescopeSession.enable = true;
      };

      programs.gamemode.enable = true;

      environment.systemPackages = [ pkgs.protonup-ng ];
      environment.sessionVariables.STEAM_EXTRA_COMPAT_TOOLS_PATHS = "\${HOME}/.steam/root/compatibilitytools.d";

      home-manager.sharedModules = [ self.modules.steam ];
    };

  perSystem =
    { pkgs, self', ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
      let
        wofiSteam = mkWofiSteam {
          inherit pkgs;
          wofi = self'.packages.wofi;
        };
      in
      {
        packages.wofi-steam = wofiSteam;

        apps.wofi-steam = {
          type = "app";
          program = lib.getExe wofiSteam;
        };
      }
    );
}
