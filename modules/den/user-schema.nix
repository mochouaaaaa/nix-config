{
  den,
  config,
  lib,
  ...
}:
let
  inherit (config) myvars;
in
{
  den.schema.user = {
    includes = [
      den.aspects.profiles.personal
      ({ user }: { includes = user.roles; })
    ];
    imports = [
      (_: {
        options.roles = lib.mkOption {
          type = lib.types.listOf lib.types.raw;
          default = [ ];
          description = "Extra role aspects; profiles.personal is always included.";
        };
        options.identity = lib.mkOption {
          default = { };
          type = lib.types.submodule {
            options =
              lib.mapAttrs
                (
                  name: default:
                  lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    inherit default;
                    description = "User identity field: ${name}.";
                  }
                )
                {
                  gitName = myvars.githubUsername;
                  email = myvars.useremail;
                  github = myvars.githubUsername;
                  signingKey = ".ssh/github.pub";
                  avatarHash = null;
                };
          };
        };
      })
    ];
  };
}
