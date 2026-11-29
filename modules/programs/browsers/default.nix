{ den, ... }:
{
  den.aspects = {

    browsers = { browsers, ... }: {
      includes = map (bw: den.aspects.browsers._.${bw}) browsers;
    };

    desktop-user = {
      includes = [ (den.aspects.browsers { browsers = [ "firefox" ]; }) ];
    };

  };
}
