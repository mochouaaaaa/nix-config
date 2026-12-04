{ den, ... }:
{
  den.aspects = {

    launchers = { launchers, ... }: {
      includes = map (launcher: den.aspects.launcher.provides.${launcher}) launchers;
    };

  };
}
