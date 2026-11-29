{ den, ... }: {
  den.aspects.profiles.desktop.base = {
    includes = [
      den.aspects.core
      den.aspects.profiles.cli.base
      den.aspects.desktop.base
      den.aspects.desktop.user
      den.aspects.hardware.desktop
    ];
    nixos = _: { };
    homeManager = _: { };
  };
}
