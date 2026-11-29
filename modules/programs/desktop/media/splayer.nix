{
  den.aspects.media.provides.splayer.homeManager = { pkgs, ... }: {

    home.packages = with pkgs; [
      splayer-next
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
        lib.optionals (lib.elem pkgs.splayer-next homePackages)
          [ ".config/SPlayer" ];
    };

}
