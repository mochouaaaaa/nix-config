_: {
  den.aspects.desktop.shell.noctalia.hyprland.homeManager =
    {
      mylib,
      ...
    }:
    {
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
