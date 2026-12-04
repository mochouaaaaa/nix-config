{ den, lib, ... }:
{
  den.aspects = {
    core.home-manager.provides.defaults =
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
      includes = [ den.aspects.core.home-manager.provides.defaults ];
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
