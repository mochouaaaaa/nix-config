{
  flake.aspects = { aspects, ... }: {
    desktop-security.provides.configured = { security }: {
      includes = map (program: aspects.desktop-programs._.security._.${program}) security;
      homeManager = _: { };
    };
  };
}
