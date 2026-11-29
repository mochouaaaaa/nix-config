{ den, lib, ... }:

{
  den.aspects = {
    core.provides.home-manager-generic =
      { class, ... }:
      lib.optionalAttrs (class == "nixos" || class == "darwin") {

        ${class} = { homeManagerNixpkgsInput, ... }: {
          home-manager = {
            backupFileExtension = "home-manager.backup";
            overwriteBackup = true;

            # An explicit Home Manager nixpkgs input selects a private package set.
            # Otherwise, reuse the system package set.
            useGlobalPkgs = homeManagerNixpkgsInput == null;
            useUserPackages = true;
          };
        };
      };

    core = {
      includes = [ den.aspects.core._.home-manager-generic ];
      nixos =
        { inputs, pkgs, ... }:
        {
          home-manager.extraSpecialArgs = {
            pkgsStable = import inputs.nixpkgs-stable {
              inherit (pkgs.stdenv.hostPlatform) system;
              config.allowUnfree = true;
            };
          };
        };

      darwin = _: { };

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
