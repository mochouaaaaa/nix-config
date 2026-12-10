{
  den.aspects.desktop.sessions.niri.nixos =
    { config, lib, ... }:
    {
      programs.niri = {
        enable = true;
        useNautilus = true;
      };

      programs.uwsm.waylandCompositors.niri = {
        prettyName = "Niri";
        comment = "Niri compositor managed by UWSM";
        binPath = lib.getExe' config.programs.niri.package "niri-session";
      };
    };
}
