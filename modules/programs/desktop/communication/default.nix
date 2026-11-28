{
  flake.aspects = { aspects, ... }: {
    desktop-communication.provides.configured = { communication }: {
      includes = map (program: aspects.desktop-programs._.communication._.${program}) communication;
      homeManager = _: { };
    };
  };
}
