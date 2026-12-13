{ den, lib, ... }:
{
  # Host aspects set stateVersion for nested homes; standalone homes need a fallback.
  den.default.homeManager.home.stateVersion = lib.mkDefault "24.11";

  # User-level content normally attached via den.schema.user.includes; standalone
  # homes resolve at home scope and need it attached here as well.
  den.schema.home.includes = [
    den.aspects.profiles.personal
    den.policies.hm-platforms
    ({ home }: { includes = home.user.roles or [ ]; })
    # Bound to a declared host: pull in the host aspect so its HM content reaches the standalone home.
    ({ home }: lib.optionalAttrs (home.host ? class) { includes = [ home.host.aspect ]; })
  ];
}
