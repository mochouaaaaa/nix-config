{ den, ... }: {
  den.aspects.profiles.desktop.sessions.niri = {
    includes = [
      den.aspects.profiles.desktop.session
      den.aspects.desktop.sessions.niri
      den.aspects.desktop-shell.provides.noctalia
      (den.aspects.display-managers { dm = "noctalia"; })
      den.aspects.launcher.provides.vicinae
    ];
    nixos = _: { };
    homeManager = _: { };
  };
}
