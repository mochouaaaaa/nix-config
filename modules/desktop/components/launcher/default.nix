{ den, ... }:
{
  den.aspects = {

    launchers = { launchers, ... }: {
      includes = map (launcher: den.aspects.launcher._.${launcher}) launchers;
    };

  };
}
