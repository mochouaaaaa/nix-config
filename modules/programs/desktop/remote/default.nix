{ den, ... }:
{
  den.aspects.programs.desktop.remote.includes = [
    den.aspects.programs.desktop.remote.provides.remmina
    den.aspects.programs.desktop.remote.provides.rustdesk
  ];
}
