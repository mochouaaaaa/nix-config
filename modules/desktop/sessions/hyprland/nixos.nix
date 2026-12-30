{ inputs, ... }:
{
  den.aspects.desktop.sessions.hyprland.nixos =
    { pkgs, ... }:
    let
      packages = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      xdg.portal.config.hyprland = {
        default = [
          "hyprland"
          "gtk"
        ];
        "org.freedesktop.impl.portal.Secret" = "oo7-portal";
      };

      programs.hyprland = {
        enable = true;
        package = packages.hyprland;
        portalPackage = packages.xdg-desktop-portal-hyprland;
        withUWSM = true;
      };
    };
}
