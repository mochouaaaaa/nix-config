{ den, ... }: {
  den.aspects.profiles.desktop.sessions.umbriel = {
    includes = [
      den.aspects.profiles.desktop.session
      den.aspects.desktop.sessions.umbriel
      (den.aspects.display-managers { dm = "noctalia"; })
    ];
    nixos = _: { };
    homeManager = _: { };
  };
}
