{ den, ... }: {
  den.aspects.profiles.desktop.sessions.kde = {
    includes = [
      den.aspects.profiles.desktop.session
      den.aspects.desktop.sessions.kde
    ];
    nixos = _: { };
    homeManager = _: { };
  };
}
