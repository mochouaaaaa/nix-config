{ den, ... }:
{
  den.aspects = {
    desktop-office.includes = [
      den.aspects.desktop-programs._.office._.wps
    ];
  };
}
