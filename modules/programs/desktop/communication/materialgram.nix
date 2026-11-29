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
    ({ user }: {
      nixos = {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      homePackages = config.home-manager.users.${user.userName}.home.packages or [ ];
    })
  ];
    in
    {
      profiles.preservation.users.${username}.directories =
        lib.optionals (lib.elem pkgs.materialgram homePackages)
          [
            ".local/share/materialgram"
            ".local/share/TelegramDesktop"
          ];
    };

}
