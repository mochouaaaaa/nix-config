{ den, ... }:
{
  den.aspects = {
    desktop-security = { security }: {
      includes = map (program: den.aspects.desktop-programs._.security._.${program}) security;
      homeManager = _: { };
    };
  };
}
