# Newer darwin clang makes -Wincompatible-pointer-types an error, which breaks
# these packages' C/ObjC sources. Downgrade it back to a warning.
{ ... }: {
  flake.overlays.darwinIncompatiblePointerTypes =
    final: prev:
    let
      relax =
        drv:
        drv.overrideAttrs (old: {
          env = (old.env or { }) // {
            NIX_CFLAGS_COMPILE = toString [
              (old.env.NIX_CFLAGS_COMPILE or "")
              "-Wno-error=incompatible-pointer-types"
            ];
          };
        });
    in
    prev.lib.optionalAttrs prev.stdenv.hostPlatform.isDarwin {
      # gitstatus vendors romkatv's libgit2 fork via its own callPackage.
      gitstatus = prev.gitstatus.override {
        callPackage = fn: args: final.callPackage fn (args // { libgit2 = relax prev.libgit2; });
      };
      gfxstream = relax prev.gfxstream;
    };
}
