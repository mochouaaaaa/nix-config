{
  den.aspects.communication.provides.discord.homeManager =
    {
      pkgs,
      ...
    }:
    {

      programs.discord = {
        enable = true;
        package = pkgs.vencord;
      };

      programs.vesktop.enable = true;

    };

  den.aspects.preservation.includes = [
    ({ user }: {
      nixos =
        {
          lib,
          config,
          ...
        }:
        {
          profiles.preservation.users.${user.userName}.directories =
            lib.optionals config.home-manager.users.${user.userName}.programs.vesktop.enable
              [
                ".config/vesktop"
              ];
        };
    })
  ];

}
