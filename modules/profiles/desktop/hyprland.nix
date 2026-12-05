{ den, ... }: {
  den.aspects.profiles.desktop.sessions.hyprland = {
    includes = [
      den.aspects.profiles.desktop.session
      den.aspects.desktop.sessions.hyprland
      (den.aspects.display-managers { dm = "noctalia"; })
      den.aspects.desktop-shell.provides.noctalia
      den.aspects.launcher.provides.vicinae

    ];
    nixos = _: { };
    homeManager = _: { };
  };
}
