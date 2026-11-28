{
  flake.aspects = { aspects, ... }: {
    desktop-email.provides.configured = { email }: {
      includes = [ aspects.desktop-programs._.email._.${email} ];
      nixos = _: { };
      homeManager = _: { };
    };
  };
}
