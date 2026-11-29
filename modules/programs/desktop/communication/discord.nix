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

  den.aspects.preservation.nixos =
    {
      lib,
      config,
      username,
      ...
    }:
    {
      profiles.preservation.users.${username}.directories =
        lib.optionals config.home-manager.users.${username}.programs.vesktop.enable
          [
            ".config/vesktop"
          ];
    };

}
