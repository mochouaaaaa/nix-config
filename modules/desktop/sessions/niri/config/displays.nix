{
  den.aspects.desktop.sessions.niri.homeManager =
    { host, ... }:
    {
      wayland.windowManager.niri.settings._children = map (display: {
        output = {
          _args = [ display.name ];
          mode._args = [ display.mode ];
          inherit (display) scale;
          variable-refresh-rate._args = [ ];
        };
      }) host.desktop.displays;
    };
}
