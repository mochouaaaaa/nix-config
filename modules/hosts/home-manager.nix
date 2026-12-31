{ lib, ... }:
{
  flake-file.inputs.home-manager = {
    url = "github:nix-community/home-manager/master";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.schema.hm-host.includes = [
    {
      os.home-manager = {
        backupFileExtension = "home-manager.backup";
        overwriteBackup = true;
        useGlobalPkgs = lib.mkDefault true;
        useUserPackages = true;
      };
    }
  ];

  den.default.homeManager =
    { lib, config, ... }:
    let
      hasBackHM = lib.hasAttrByPath [ "home" "backupFileExtension" ] config;
    in
    {
      systemd.user.startServices = "sd-switch";
      home = lib.optionalAttrs hasBackHM {
        backupFileExtension = "home-manager.backup";
        overwriteBackup = true;
      };
    };
}
