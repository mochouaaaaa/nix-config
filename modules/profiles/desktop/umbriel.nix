{ den, ... }: {
  den.aspects.profiles.desktop.sessions.umbriel = {
    includes = [
      den.aspects.profiles.desktop.base
      den.aspects.profiles.desktop.session
      den.aspects.desktop.sessions.umbriel
    ];
  };
}
