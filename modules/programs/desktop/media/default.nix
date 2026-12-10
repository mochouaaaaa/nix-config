{ den, ... }:
{
  den.aspects.programs.desktop.media.includes = [
    den.aspects.programs.desktop.media.live
    den.aspects.programs.desktop.media.mpv
    den.aspects.programs.desktop.media.splayer
  ];

  den.aspects.programs.desktop.media.mpv.hmLinux.xdg.mimeApps.defaultApplications = {
    "application/ogg" = "mpv.desktop";
    "application/x-ogg" = "mpv.desktop";
  };
}
