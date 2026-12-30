{ lib, ... }:
let
  inherit (lib) mkOption types;
  pathMetadata = {
    user = mkOption {
      type = types.nullOr types.str;
      default = null;
    };
    group = mkOption {
      type = types.nullOr types.str;
      default = null;
    };
    mode = mkOption {
      type = types.nullOr types.str;
      default = null;
    };
    how = mkOption {
      type = types.nullOr types.str;
      default = null;
    };
    inInitrd = mkOption {
      type = types.nullOr types.bool;
      default = null;
    };
    configureParent = mkOption {
      type = types.nullOr types.bool;
      default = null;
    };
  };
  directory = types.submodule {
    options = pathMetadata // {
      directory = mkOption { type = types.str; };
    };
  };
  file = types.submodule {
    options = pathMetadata // {
      file = mkOption { type = types.str; };
    };
  };
  pathType = types.submodule {
    options = {
      directories = mkOption {
        type = types.listOf (types.either types.str directory);
        default = [ ];
      };
      files = mkOption {
        type = types.listOf (types.either types.str file);
        default = [ ];
      };
    };
  };
  # Both system and home entries end up in NixOS preserveAt, never HM.
  collectPaths =
    key: entries:
    let
      normalize =
        path: if builtins.isAttrs path then lib.filterAttrs (_: value: value != null) path else path;
    in
    lib.unique (lib.concatMap (e: map normalize (e.${key} or [ ])) entries);
in
{
  den.attributes.persist = {
    description = "System paths kept under the configured persistence root.";
    type = pathType;
  };
  den.attributes.persistHome = {
    description = "Home paths kept under the configured persistence root.";
    type = pathType;
  };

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
