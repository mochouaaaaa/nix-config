{ den, ... }:
{
  den.aspects.programs.browsers.selected = { enabled, ... }: {
    includes = map (browser: den.aspects.programs.browsers.${browser}) enabled;
  };
}
