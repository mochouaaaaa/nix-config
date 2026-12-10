{ den, ... }: {
  den.aspects.desktop.launcher.selected = { enabled, ... }: {
    includes = map (name: den.aspects.desktop.launcher.${name}) enabled;
  };
}
