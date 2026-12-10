{ den, ... }:
{
  den.schema.user.imports = [
    { identity.avatarHash = "sha256-xNnccpACVHCXLHs7rWYLdyAKGSbRcG2/u1U4PDECKbw="; }
  ];

  den.aspects.profiles.personal.includes = [
    (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.profiles.desktop.session) {
      homeManager =
        {
          pkgs,
          user,
          lib,
          ...
        }:
        lib.mkIf (user.identity.github != null && user.identity.avatarHash != null) {
          home.file.".face".source = pkgs.fetchurl {
            url = "https://github.com/${user.identity.github}.png";
            hash = user.identity.avatarHash;
          };
        };
    })
  ];
}
