{ den, ... }: {
  den.aspects.profiles.desktop.sessions.cosmic = {
    includes = [
      den.aspects.profiles.desktop.session
      den.aspects.desktop.sessions.cosmic
    ];
    nixos = _: { };
    homeManager = _: { };
  };
}
