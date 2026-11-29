{ den, ... }: {
  den.aspects.profiles.desktop.sessions.niri = {
    includes = [
      den.aspects.desktop.sessions.niri
      den.aspects.desktop-shell._.noctalia
      (den.aspects.display-managers { dm = "noctalia"; })
      den.aspects.launcher._.vicinae
    ];
    nixos = _: { };
    homeManager = _: { };
  };
}
