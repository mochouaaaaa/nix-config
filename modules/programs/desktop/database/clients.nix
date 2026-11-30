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
  den.aspects.database.provides.clients.homeManager =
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

  # Preserve TinyRDM data only when its package is in the user's effective
  # Home Manager package set.
  den.aspects.preservation.includes = [
    (
      { user }:
      {
        nixos =
          {
            lib,
            pkgs,
            config,
            ...
          }:
          let
            inherit (user) userName;
            homePackages = config.home-manager.users.${userName}.home.packages or [ ];
            tiny-rdm = mkTinyRdm pkgs;
          in
          {
            profiles.preservation.users.${userName}.directories =
              lib.optionals (lib.elem tiny-rdm homePackages)
                [
                  ".config/TinyRDM"
                ];
          };
      }
    )
  ];
}
