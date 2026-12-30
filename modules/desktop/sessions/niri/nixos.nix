{
  den.aspects.desktop.sessions.niri.nixos =
    { config, lib, ... }:
    {
      xdg.portal.config.niri = {
        default = [ "gtk" ];
        # Keep NixOS's GNOME/GTK routing, but use our keyring instead of gnome-keyring.
        "org.freedesktop.impl.portal.Secret" = lib.mkForce "oo7-portal";
      };

      programs.niri = {
        enable = true;
        useNautilus = false;
      };

      programs.uwsm.waylandCompositors.niri = {
        prettyName = "Niri";
        comment = "Niri compositor managed by UWSM";
        binPath = lib.getExe' config.programs.niri.package "niri-session";
      };
    };
}
