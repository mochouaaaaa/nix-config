{ den, ... }:
{
  den.aspects.development.editors.neovide.includes = [
    (den.lib.policy.when (
      { hasAspect, ... }: hasAspect den.aspects.desktop.sessions.niri
    ) den.aspects.development.editors.neovide.niri)
  ];

  den.aspects.development.editors.neovide.niri.homeManager = {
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
