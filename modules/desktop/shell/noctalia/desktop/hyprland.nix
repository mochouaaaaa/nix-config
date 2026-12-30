{
  den.aspects.desktop.shell.noctalia.hyprland = {
    noctalia-templates.builtin_ids = [ "hyprland" ];

    homeManager =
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
          };
        };
      };
  };
}
