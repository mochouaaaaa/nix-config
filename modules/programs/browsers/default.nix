{ den, ... }:
{
  den.aspects.browsers = { browsers, ... }: {
    includes = map (browser: den.aspects.browsers._.${browser}) browsers;
  };

  den.aspects.desktop.user = {
    includes = [ (den.aspects.browsers { browsers = [ "firefox" ]; }) ];
  };
}
