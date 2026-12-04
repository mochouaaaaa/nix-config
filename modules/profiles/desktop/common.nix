{ den, ... }: {
  den.aspects.profiles.desktop.session = {
    nixos = _: { };
  };

  den.aspects.profiles.desktop.base = {
    includes = [
      den.aspects.profiles.cli.base
      den.aspects.desktop.base
      den.aspects.desktop.user
      den.aspects.hardware.desktop
    ];
    nixos = _: { };
    homeManager = _: { };
  };

  den.aspects.profiles.desktop.development = {
    includes = [
      den.aspects.profiles.workstation.development
    ];
  };
}
