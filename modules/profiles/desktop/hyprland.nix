{ den, ... }: {
  den.aspects.profiles.desktop.sessions.hyprland = {
    includes = [ den.aspects.desktop.sessions.hyprland ];
    nixos = _: { };
    homeManager = _: { };
  };
}
