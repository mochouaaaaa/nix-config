_:
let
  mkDesktop = name: {
    system.nixos = {
      tags = [ "${name}-Desktop" ];
    };
  };
in
{
  den.aspects = {
    desktop.sessions.hyprland.nixos = mkDesktop "Hyprland";
    desktop.sessions.niri.nixos = mkDesktop "Niri";
    desktop.sessions.umbriel.nixos = mkDesktop "Umbriel";
    desktop.sessions.kde.nixos = mkDesktop "KDE";
  };
}
