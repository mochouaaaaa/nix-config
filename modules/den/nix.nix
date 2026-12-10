{ den, ... }:
let
  routeSettings =
    intoClass:
    den.lib.policy.route {
      fromClass = "nix";
      inherit intoClass;
      path = [
        "nix"
        "settings"
      ];
    };
in
{
  den.classes.nix.description = "Shared Nix settings for hosts and Home Manager";

  den.policies.nix-settings-to-host = { host, ... }: [ (routeSettings host.class) ];
  den.policies.nix-settings-to-home-manager = _: [ (routeSettings "homeManager") ];

  den.schema.host.includes = [ den.policies.nix-settings-to-host ];
  den.schema.user.includes = [ den.policies.nix-settings-to-home-manager ];
}
