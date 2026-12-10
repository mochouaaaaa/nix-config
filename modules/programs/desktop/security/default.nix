{ den, ... }:
{
  den.aspects.programs.desktop.security.selected = { enabled, ... }: {
    includes = map (program: den.aspects.programs.desktop.security.${program}) enabled;
  };
}
