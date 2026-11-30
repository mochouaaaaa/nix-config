{ den, lib, ... }:
let
  hmPlatforms =
    { aspect-chain }:
    den.batteries.forward {
      each = [
        "Linux"
        "Darwin"
        "Aarch64"
        "64bit"
      ];
      fromClass = platform: "hm${platform}";
      intoClass = _: "homeManager";
      intoPath = _: [ ];
      fromAspect = _: lib.head aspect-chain;
      guard = { pkgs, ... }: platform: lib.mkIf pkgs.stdenv.hostPlatform."is${platform}";
      adaptArgs = { config, ... }: { osConfig = config; };
    };
in
{
  den.schema.home.includes = [ hmPlatforms ];
  den.aspects.hm-platforms.includes = [ hmPlatforms ];
  den.aspects.linux.includes = [ den.aspects.hm-platforms ];
  den.aspects.darwin.includes = [ den.aspects.hm-platforms ];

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
