{ den, ... }:
{
  den.aspects.display-managers = { dm, ... }: {
    includes = [ den.aspects.display-managers._.${dm} ];
  };

  den.aspects.desktop.user = {
    includes = [ den.aspects.display-managers._.noctalia ];
  };
}
