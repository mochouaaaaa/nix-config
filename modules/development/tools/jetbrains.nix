{
  den.aspects.development.ides.homeManager = { inputs, pkgs, ... }: {
    home.packages = [
      inputs.mochou_nur.packages.${pkgs.stdenv.hostPlatform.system}.jetbra-free
    ];
  };

  den.aspects.preservation.includes = [
    ({ user }: {
      nixos = {
      inputs,
      lib,
      pkgs,
      config,
      ...
    }:
    let
      homePackages = config.home-manager.users.${user.userName}.home.packages;
    })
  ];
      jetbra = inputs.mochou_nur.packages.${pkgs.stdenv.hostPlatform.system}.jetbra-free;
    in
    {
      profiles.preservation.users.${username}.directories = lib.optionals (lib.elem jetbra homePackages) [
        ".config/JetBrains"
        ".cache/JetBrains"
        ".local/share/JetBrains"
        ".config/.jetbra-free"
      ];
    };
}
