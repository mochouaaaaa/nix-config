{
  den.aspects.communication.provides.materialgram.homeManager =
    {
      pkgs,
      ...
    }:
    {
      home.packages = [
        pkgs.materialgram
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
            inherit (user) userName;
            homePackages = config.home-manager.users.${userName}.home.packages or [ ];
          in
          {
            profiles.preservation.users.${userName}.directories =
              lib.optionals (lib.elem pkgs.materialgram homePackages)
                [
                  ".local/share/materialgram"
                  ".local/share/TelegramDesktop"
                ];
          };
      }
    )
  ];

}
