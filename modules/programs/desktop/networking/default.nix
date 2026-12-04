{ den, ... }:
{
  den.aspects.programs.desktop.networking.configured = { networking }: {
    includes = map (program: den.aspects.programs.desktop.networking.provides.${program}) networking;
    nixos = _: { };
    darwin = _: { };
  };
}
