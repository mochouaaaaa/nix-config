{ den, ... }:
{
  den.aspects.desktop-shell.provides.noctalia.hyprland.homeManager =
    {
      host,
      lib,
      mylib,
      ...
    }:
    lib.optionalAttrs (host.hasAspect den.aspects.profiles.desktop.sessions.hyprland) {
      programs.noctalia = mylib.mkForceRecursive {
        settings = {
          bar = {
            widgets = {
              concave_edge_corners = true;
            };
          };
          theme = {
            templates = {
              builtin_ids = [
                "hyprland"
              ];
            };
          };
        };
      };
    };
}
