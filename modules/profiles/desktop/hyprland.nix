{ den, ... }: {
  den.aspects.profiles.desktop.sessions.hyprland = {
    includes = [
      den.aspects.profiles.desktop.base
      den.aspects.profiles.desktop.session
      den.aspects.desktop.sessions.hyprland
      den.aspects.desktop.launcher.vicinae

    ];
  };
}
