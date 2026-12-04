{ den, ... }:
{
  den.aspects.programs.browsers.configured = { browsers, ... }: {
    includes = map (browser: den.aspects.programs.browsers.provides.${browser}) browsers;
  };
}
