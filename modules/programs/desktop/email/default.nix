{ den, ... }:
{
  den.aspects.programs.desktop.email = { email }: {
    includes = [ den.aspects.email._.${email} ];
    nixos = _: { };
    homeManager = _: { };
  };
}
