{ self, lib, ... }:
let
  mkOpenBooks =
    {
      pkgs,
      zathura,
      wofi,
    }:
    pkgs.stdenvNoCC.mkDerivation {
      pname = "open-books";
      version = "0";
      dontUnpack = true;
      nativeBuildInputs = [ pkgs.makeWrapper ];
      installPhase = ''
        install -Dm755 ${./open-books.sh} $out/bin/open-books
        patchShebangs $out/bin/open-books
        wrapProgram $out/bin/open-books --prefix PATH : ${
          lib.makeBinPath [
            pkgs.fd
            wofi
            zathura
          ]
        }
      '';
      meta.mainProgram = "open-books";
    };
in
{
  flake.modules.openBooks =
    { pkgs, ... }:
    let
      isLinux = pkgs.stdenv.hostPlatform.isLinux;
      openBooks = mkOpenBooks {
        inherit pkgs;
        zathura = self.packages.${pkgs.stdenv.hostPlatform.system}.zathura;
        wofi = self.packages.${pkgs.stdenv.hostPlatform.system}.wofi;
      };
    in
    {
      home.packages = lib.optional isLinux openBooks;

      custom.whichKey.menu = lib.mkIf isLinux {
        r = {
          desc = "read a book";
          order = 80;
          cmd = lib.getExe openBooks;
        };
      };
    };

  perSystem =
    { pkgs, self', ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
      let
        openBooks = mkOpenBooks {
          inherit pkgs;
          zathura = self'.packages.zathura;
          wofi = self'.packages.wofi;
        };
      in
      {
        packages.open-books = openBooks;

        apps.open-books = {
          type = "app";
          program = lib.getExe openBooks;
        };
      }
    );
}
