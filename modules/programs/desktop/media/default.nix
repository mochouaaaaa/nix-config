{ den, ... }:
{
  den.aspects.programs.desktop.media.includes = [
    den.aspects.programs.desktop.media.provides.live
    den.aspects.programs.desktop.media.provides.mpv
    den.aspects.programs.desktop.media.provides.splayer
  ];
}
