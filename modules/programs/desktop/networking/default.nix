{ den, ... }:
{
  den.aspects.programs.desktop.networking.selected = { enabled, ... }: {
    includes = map (program: den.aspects.programs.desktop.networking.${program}) enabled;
  };
}
