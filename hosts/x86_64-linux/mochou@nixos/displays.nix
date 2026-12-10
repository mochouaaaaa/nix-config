{ lib, ... }:
let
  # Session is a declared host fact (host.desktop.session); policy predicates do not receive host.
  forSession =
    name: content:
    { host, ... }:
    lib.optionalAttrs (host.desktop.session == name) content;
in
{
  includes = [
    (forSession "niri" {
      homeManager.wayland.windowManager.niri.settings._children = [
        {
          output = {
            _args = [ "LG Electronics LG HDR 4K 0x00052C1D" ];
            mode._args = [ "3840x2160@59.951" ];
            scale = 1.5;
            variable-refresh-rate._args = [ ];
          };
        }
      ];
    })
    (forSession "umbriel" {
      homeManager.programs.umbriel.settings.output.DP-1 = {
        mode = "3840x2160@60";
        position = [
          0
          0
        ];
        scale = 1.5;
        vrr = "fullscreen";
        hdr = "auto";
      };
    })
  ];
}
