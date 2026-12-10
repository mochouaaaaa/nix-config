{ den, ... }:
{
  den.aspects.programs.desktop.communication.selected = { enabled, ... }: {
    includes = map (program: den.aspects.programs.desktop.communication.${program}) enabled;
  };
}
