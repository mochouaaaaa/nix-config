{ den, ... }:
{
  den.aspects = {
    desktop-networking.provides.configured = { networking }: {
      includes = map (program: den.aspects.desktop-programs._.networking._.${program}) networking;
      nixos = _: { };
      darwin = _: { };
    };
  };
}
