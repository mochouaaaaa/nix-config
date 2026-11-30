{
  den.aspects.media.provides.splayer.homeManager = { pkgs, ... }: {

    home.packages = with pkgs; [
      splayer-next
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
              lib.optionals (lib.elem pkgs.splayer-next homePackages)
                [
                  ".config/SPlayer"
                ];
          };
      }
    )
  ];
}
