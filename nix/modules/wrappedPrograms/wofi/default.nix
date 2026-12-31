{ self, lib, ... }:
let
  mkWofi =
    pkgs:
    let
      configDir = ./.config/wofi;

      # Writes ~/.config/wofi/style.css as the chosen theme plus style.css. It is
      # generated, not linked, so the theme can change at runtime.
      setTheme = pkgs.writeShellApplication {
        name = "wofi-theme";
        runtimeInputs = [ pkgs.coreutils ];
        runtimeEnv.WOFI_CONFIG_DIR = "${configDir}";
        text = builtins.readFile ./wofi-theme.sh;
      };

      wofiWrapped = pkgs.symlinkJoin {
        name = "wofi-wrapped";
        paths = [
          pkgs.wofi
          setTheme
        ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/wofi \
            --run '[ -e "$HOME/.config/wofi/style.css" ] || ${lib.getExe setTheme} catppuccin-mocha' \
            --add-flags "--conf ${configDir}/config"
        '';
        meta.mainProgram = "wofi";
        passthru = { inherit setTheme configDir; };
      };
    in
    wofiWrapped;
in
{
  flake.modules.wofi =
    { pkgs, ... }:
    {
      home.packages = [ self.packages.${pkgs.stdenv.hostPlatform.system}.wofi ];
    };

  perSystem =
    { pkgs, self', ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      packages.wofi = mkWofi pkgs;

      apps.wofi = {
        type = "app";
        program = lib.getExe self'.packages.wofi;
      };
    };
}
