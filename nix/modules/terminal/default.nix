{ self, lib, ... }:
let
  terminalPackageType =
    lib.types.addCheck lib.types.package (
      pkg:
      (pkg ? runApp && builtins.isFunction pkg.runApp)
      && (pkg ? wrapApp && builtins.isFunction pkg.wrapApp)
    )
    // {
      description = "package with passthru.runApp and passthru.wrapApp functions";
    };
in
{
  perSystem =
    { pkgs, self', ... }:
    {
      packages.terminal =
        if pkgs.stdenv.hostPlatform.isLinux then self'.packages.ghostty else self'.packages.alacritty;
    };

  flake.modules.terminal =
    { pkgs, config, ... }:
    let
      terminal = config.custom.terminal;
    in
    {
      options.custom.terminal = lib.mkOption {
        type = terminalPackageType;
        default = self.packages.${pkgs.stdenv.hostPlatform.system}.terminal;
        description = "Terminal emulator package implementing runApp and wrapApp in passthru.";
      };

      config.custom.whichKey.menu = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        t.submenu.n = {
          desc = "new terminal";
          submenu = {
            t = {
              desc = "tmux";
              cmd = terminal.runApp {
                cmd = "/usr/bin/env zsh -c \"tmux new-session -s $USER || tmux a\"";
              };
            };
            n = {
              desc = "No tmux";
              cmd = lib.getExe terminal;
            };
          };
        };
      };
    };
}
