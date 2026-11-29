{ den, ... }: {
  den.aspects.profiles.desktop.sessions.umbriel = {
    includes = [ den.aspects.desktop.sessions.umbriel ];
    nixos = _: { };
    homeManager = _: { };
  };
}
