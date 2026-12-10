{ den, ... }:
{
  den.aspects.programs.desktop.email.selected = { enabled, ... }: {
    includes = map (program: den.aspects.programs.desktop.email.${program}) enabled;
  };
}
