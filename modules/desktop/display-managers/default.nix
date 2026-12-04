{ den, ... }:
{
  den.aspects.display-managers = { dm, ... }: {
    includes = [ den.aspects.display-managers.provides.${dm} ];
  };
}
