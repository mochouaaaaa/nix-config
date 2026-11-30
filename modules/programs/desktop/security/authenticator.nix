{
  den.aspects.security.provides.authenticator.includes = [
    ({ user }: {
      nixos = { pkgs, ... }: {
        home-manager.users.${user.userName}.home.packages = [
          pkgs.ente-auth
          pkgs.authenticator
        ];
      };
    })
  ];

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
