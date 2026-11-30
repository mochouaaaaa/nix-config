{ den, lib, ... }:

{
  den.aspects = {
    core.provides.home-manager-generic =
      { class, ... }:
      lib.optionalAttrs (class == "nixos" || class == "darwin") {

        ${class} = {
          home-manager = {
            backupFileExtension = "home-manager.backup";
            overwriteBackup = true;

            useGlobalPkgs = lib.mkDefault true;
            useUserPackages = true;
          };
        };
      };

    core = {
      includes = [ den.aspects.core._.home-manager-generic ];
      homeManager =
        { lib, config, ... }:
        let
          hasBackHM = lib.hasAttrByPath [ "home" "backupFileExtension" ] config;
        in
        {
          systemd.user.startServices = "sd-switch";
          home = {
            enableNixpkgsReleaseCheck = false;
          }
          // lib.optionalAttrs hasBackHM {
            backupFileExtension = "home-manager.backup";
            overwriteBackup = true;
          };
        };

    };
  };
}
