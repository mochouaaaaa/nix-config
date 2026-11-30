{
  den.aspects.security.provides.authenticator.homeManager =
    {
      pkgs,
      ...
    }:
    {
      home.packages = [
        pkgs.ente-auth
        pkgs.authenticator
      ];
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
            userName = user.userName;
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
