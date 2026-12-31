{ inputs, ... }:
{
  flake-file.inputs.hyprland.url = "git+https://gh-proxy.com/https://github.com/hyprwm/Hyprland.git?rev=11cbc6c577b84ffb1edf4df3fc5b6128c3ae6947&shallow=1";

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
