{
  den.aspects.development.ides.homeManager = { inputs, pkgs, ... }: {
    home.packages = [
      inputs.mochou_nur.packages.${pkgs.stdenv.hostPlatform.system}.jetbra-free
    ];
  };

  den.aspects.preservation.includes = [
    (
      { user }:
      {
        nixos =
          {
            inputs,
            lib,
            pkgs,
            config,
            ...
          }:
          let
            userName = user.userName;
            homePackages = config.home-manager.users.${userName}.home.packages;
            jetbra = inputs.mochou_nur.packages.${pkgs.stdenv.hostPlatform.system}.jetbra-free;
          in
          {
            profiles.preservation.users.${userName}.directories =
              lib.optionals (lib.elem jetbra homePackages) [
                ".config/JetBrains"
                ".cache/JetBrains"
                ".local/share/JetBrains"
                ".config/.jetbra-free"
              ];
          };
      }
    )
  ];
}
