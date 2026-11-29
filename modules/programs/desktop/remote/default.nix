{ den, ... }:
{
  den.aspects = {
    desktop-remote.includes = [
      den.aspects.desktop-programs._.remote._.remmina
      den.aspects.desktop-programs._.remote._.rustdesk
    ];
  };
}
