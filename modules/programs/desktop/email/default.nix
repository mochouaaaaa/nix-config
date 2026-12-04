{ den, ... }:
{
  den.aspects.programs.desktop.email.configured = { email }: {
    includes = [ den.aspects.programs.desktop.email.provides.${email} ];
    nixos = _: { };
    homeManager = _: { };
  };
}
