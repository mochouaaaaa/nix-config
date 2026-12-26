{ lib, ... }:
let
  # Both system and home entries end up in NixOS preserveAt, never HM.
  collectPaths = key: entries: lib.unique (lib.concatMap (e: e.${key} or [ ]) entries);
in
{
  den.quirks.persist.description = "System paths kept under the configured persistence root.";
  den.quirks.persistHome.description = "Home paths kept under the configured persistence root.";

  den.aspects.preservation = {
    settings.persistencePath = lib.mkOption {
      type = lib.types.str;
      default = "/nix/persistence";
      description = "Root path for persistent system and home state.";
    };

    collect = {
      nixos =
        { persist, host, ... }:
        {
          preservation.preserveAt.${host.settings.preservation.persistencePath} = {
            directories = collectPaths "directories" persist;
            files = collectPaths "files" persist;
          };
        };
      includes = [
        (
          { user }:
          {
            nixos =
              { persistHome, host, ... }:
              {
                preservation.preserveAt.${host.settings.preservation.persistencePath}.users.${user.userName} = {
                  commonMountOptions = [ "x-gvfs-hide" ];
                  directories = collectPaths "directories" persistHome;
                  files = collectPaths "files" persistHome;
                };
              };
          }
        )
      ];
    };
  };
}
