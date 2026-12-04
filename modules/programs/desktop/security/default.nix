{ den, ... }:
{
  den.aspects.programs.desktop.security.configured = { security }: {
    includes = map (program: den.aspects.programs.desktop.security.provides.${program}) security;
    homeManager = _: { };
  };
}
