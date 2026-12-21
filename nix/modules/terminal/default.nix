{ self, lib, ... }:
let
  terminalPackageType = lib.types.addCheck lib.types.package (
    pkg:
    (pkg ? runApp && builtins.isFunction pkg.runApp)
    && (pkg ? wrapApp && builtins.isFunction pkg.wrapApp)
  ) // {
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
    { pkgs, ... }:
    {
      options.custom.terminal = lib.mkOption {
        type = terminalPackageType;
        default = self.packages.${pkgs.stdenv.hostPlatform.system}.terminal;
        description = "Terminal emulator package implementing runApp and wrapApp in passthru.";
      };
    };
}
