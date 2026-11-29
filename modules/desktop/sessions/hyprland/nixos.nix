{
  den.aspects = {
    desktop.sessions.hyprland = {
      includes = [
        (
          { user }:
          {
            nixos =
              {
                lib,
                pkgs,
                inputs,
                config,
                ...
              }:
              let
                nixosHyprland = config.programs.hyprland;
                userName = user.userName;
              in
              {
                programs.hyprland = {
                  enable = true;
                  # package = pkgs.hyprland;
                  package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
                  portalPackage =
                    inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
                  withUWSM = true;
                };

                services.displayManager.noctalia-greeter.settings.session.default = "hyprland-uwsm";

                # Keep the NixOS-dependent Home Manager compatibility adjustments here.
                home-manager.users.${userName}.imports = lib.optionals (config ? home-manager) [
                  (
                    { lib, config, ... }:
                    {
                      config = lib.mkIf nixosHyprland.enable (
                        lib.mkMerge [
                          {
                            wayland.windowManager.hyprland = {
                              package = lib.mkForce null;
                              portalPackage = lib.mkForce null;
                              systemd.enable = lib.mkForce (!nixosHyprland.withUWSM);
                            };

                            xdg.portal.extraPortals = [ nixosHyprland.portalPackage ];
                          }

                          (lib.mkIf nixosHyprland.withUWSM {
                            wayland.systemd.target = lib.mkForce "graphical-session.target";

                            xdg.configFile."uwsm/env" = {
                              enable = true;
                              source = "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";
                            };
                          })
                        ]
                      );
                    }
                  )
                ];
              };
          }
        )
      ];
    };
  };
}
