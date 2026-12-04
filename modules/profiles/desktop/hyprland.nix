{ den, ... }: {
  den.aspects.profiles.desktop.sessions.hyprland = {
    includes = [
      den.aspects.profiles.desktop.session
      den.aspects.desktop.sessions.hyprland
      (den.aspects.display-managers { dm = "noctalia"; })
    ];
    nixos = _: { };
    homeManager = _: { };
  };
}
