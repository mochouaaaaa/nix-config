{ den, ... }:
{
  den.aspects.security.provides.authenticator = {
    includes = [ den.aspects.hm-platforms ];

    hmLinux = { pkgs, ... }: {
      home.packages = [
        pkgs.ente-auth
        pkgs.authenticator
      ];
    };

    darwin.homebrew.casks = [ "ente-auth" ];
  };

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
          in
          {
            profiles.preservation.users.${userName}.directories =
              lib.optionals (lib.elem pkgs.authenticator homePackages) [
                {
                  directory = ".local/share/authenticator";
                  mode = "0755";
                }
              ]
              ++ lib.optionals (lib.elem pkgs.ente-auth homePackages) [
                {
                  directory = ".local/share/io.ente.auth";
                  mode = "0755";
                }
              ];
          };
      }
    )
  ];
}
