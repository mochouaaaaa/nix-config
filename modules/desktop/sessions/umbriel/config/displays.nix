{
  den.aspects.desktop.sessions.umbriel.homeManager =
    {
      config,
      lib,
      osConfig,
      ...
    }:
    let
      displays = osConfig.home-manager.users.${config.home.username}.profiles.desktop.displays;
    in
    {
      programs.umbriel.settings.output = builtins.listToAttrs (
        map (display: {
          inherit (display) name;
          value = {
            inherit (display) mode scale;
            vrr = "fullscreen";
            hdr = "auto";
          }
          // lib.optionalAttrs (builtins.length displays == 1) {
            position = [
              0
              0
            ];
          };
        }) displays
      );
    };
}
