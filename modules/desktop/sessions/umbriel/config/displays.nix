{
  den.aspects.desktop.sessions.umbriel.homeManager =
    {
      config,
      lib,
      ...
    }:
    let
      inherit (config.profiles.desktop) displays;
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
