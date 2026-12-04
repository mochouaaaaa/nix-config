{ lib, ... }:
let
  normalizeEntry =
    entry:
    if builtins.isAttrs entry && entry ? method then
      (builtins.removeAttrs entry [ "method" ])
      // {
        how = entry.how or entry.method;
      }
    else
      entry;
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
        {
          lib,
          persist,
          persistHome,
          host,
          user,
          ...
        }:
        {
          preservation.preserveAt.${host.settings.preservation.persistencePath} = {
            directories = lib.unique (
              map normalizeEntry (lib.concatMap (entry: entry.directories or [ ]) persist)
            );
            files = lib.unique (map normalizeEntry (lib.concatMap (entry: entry.files or [ ]) persist));
            users.${user.userName} = {
              commonMountOptions = [ "x-gvfs-hide" ];
              directories = lib.unique (
                map normalizeEntry (lib.concatMap (entry: entry.directories or [ ]) persistHome)
              );
              files = lib.unique (map normalizeEntry (lib.concatMap (entry: entry.files or [ ]) persistHome));
            };
          };
        };
    };
  };
}
