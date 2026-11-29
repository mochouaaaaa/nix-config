{ den, ... }:
{
  den.aspects.browsers = { browsers, ... }: {
    includes = map (browser: den.aspects.browsers._.${browser}) browsers;
  };
}
