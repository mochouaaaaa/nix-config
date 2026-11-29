{
  den.aspects = {
    desktop.sessions.niri = {
      includes = [
        (
          { user }:
          {
            nixos =
              {
                config,
                lib,
                ...
              }:
              let
                nixosNiri = config.programs.niri;
                userName = user.userName;
              in
              {
                programs.niri = {
                  enable = true;
                  useNautilus = true;
                };

                programs.uwsm.waylandCompositors = {
                  niri = {
                    prettyName = "Niri";
                    comment = "Niri compositor managed by UWSM";
                    binPath = "${lib.getExe' config.programs.niri.package "niri-session"}";
                  };
                };
                services.displayManager.noctalia-greeter.settings.session.default = "niri-uwsm";

                # Keep the NixOS-dependent Home Manager compatibility adjustments here.
                home-manager.users.${userName}.imports = lib.optionals (config ? home-manager) [
                  (
                    { lib, ... }:
                    {
                      wayland.windowManager.niri = {
                        package = lib.mkForce nixosNiri.package;
                        systemd.enable = false;
                      };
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
