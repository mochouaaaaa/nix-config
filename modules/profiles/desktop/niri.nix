{ den, ... }: {
  den.aspects.profiles.desktop.sessions.niri = {
    includes = [
      den.aspects.profiles.desktop.base
      den.aspects.profiles.desktop.session
      den.aspects.desktop.sessions.niri
      den.aspects.desktop.launcher.vicinae
    ];
  };
}
