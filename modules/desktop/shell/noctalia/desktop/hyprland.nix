{
  den.aspects.desktop.shell.noctalia.hyprland = {

    tests = { homeConfig, ... }: {
      test-hyprland-template = {
        expr = builtins.elem "hyprland" homeConfig.programs.noctalia.settings.theme.templates.builtin_ids;
        expected = true;
      };
    };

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
