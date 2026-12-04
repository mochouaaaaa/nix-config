{
  den.aspects.desktop.sessions.niri.homeManager = {
    wayland.windowManager.niri.settings = {
      _children = [
        {
          window-rule._children = [
            {
              match._props.app-id = "^(neovide)$";
            }
            { opacity = 0.85; }
          ];
        }
      ];
    };
  };
}
