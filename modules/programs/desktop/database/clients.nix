let
  mkTinyRdm =
    pkgs:
    pkgs.symlinkJoin {
      name = "tiny-rdm";
      paths = [ pkgs.tiny-rdm ];

      nativeBuildInputs = [ pkgs.makeWrapper ];

      postBuild = ''
        wrapProgram $out/bin/tiny-rdm \
          --set GDK_BACKEND x11 \
          --set GDK_DPI_SCALE 1.5
      '';
    };
in
{
  den.aspects.programs.desktop.database.provides.clients = {

    persistHome.directories = [ ".config/TinyRDM" ];

    homeManager =
      {
        lib,
        pkgs,
        ...
      }:
      let
        tiny-rdm = mkTinyRdm pkgs;
      in
      {
        home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          pkgs.dbeaver-bin
          tiny-rdm
        ];
      };
  };

}
