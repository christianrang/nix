{
  inputs,
  self,
  lib,
  ...
}:
let
  mkWifitui =
    pkgs:
    let
      theme = pkgs.writeText "wifitui-catppuccin-mocha.toml" ''
        Primary = ["#8839ef", "#cba6f7"]
        Subtle = ["#6c6f85", "#a6adc8"]
        Success = ["#40a02b", "#a6e3a1"]
        Error = ["#d20f39", "#f38ba8"]
        Normal = ["#4c4f69", "#cdd6f4"]
        Disabled = ["#9ca0b0", "#6c7086"]
        Border = ["#bcc0cc", "#45475a"]
        SignalHigh = ["#40a02b", "#a6e3a1"]
        SignalLow = ["#fe640b", "#fab387"]
        Saved = ["#1e66f5", "#89b4fa"]

        # Icons
        TitleIcon = " "
        NetworkSecureIcon = " "
        NetworkOpenIcon = " "
        NetworkUnknownIcon = " "
        NetworkSavedIcon = " "
        AccessPointIcon = " "
      '';
    in
    pkgs.symlinkJoin {
      name = "wifitui-wrapped";
      paths = [ pkgs.wifitui ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/wifitui \
          --set-default WIFITUI_THEME "${theme}"
      '';
      meta.mainProgram = "wifitui";
    };
in
{
  flake.modules.wifitui =
    { pkgs, config, ... }:
    let
      isLinux = pkgs.stdenv.hostPlatform.isLinux;
      wifitui = mkWifitui pkgs;
    in
    {
      home.packages = lib.optional isLinux wifitui;

      custom.whichKey.menu = lib.mkIf isLinux {
        n.submenu.n = {
          desc = "nmtui";
          cmd = config.custom.terminal.runApp { cmd = lib.getExe wifitui; };
        };
      };
    };

  perSystem =
    { pkgs, self', ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      packages.wifitui = mkWifitui pkgs;

      apps.wifitui = {
        type = "app";
        program = lib.getExe self'.packages.wifitui;
      };
    };
}

