{ den, ... }:
{
  den.aspects.programs.desktop.security = { security }: {
    includes = map (program: den.aspects.security._.${program}) security;
    homeManager = _: { };
  };
}
