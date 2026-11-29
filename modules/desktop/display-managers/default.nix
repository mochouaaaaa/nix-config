{ den, ... }:
{
  den.aspects = {

    display-managers = { dm, ... }: {
      includes = [ den.aspects.display-managers._.${dm} ];
    };

    desktop-user = {
      includes = [ den.aspects.display-managers._.noctalia ];
    };

  };
}
