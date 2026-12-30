{ lib, ... }:
let
  displayType = lib.types.listOf (
    lib.types.submodule {
      options = {
        name = lib.mkOption {
          type = lib.types.addCheck lib.types.str (value: value != "");
          description = "Monitor name as reported by the selected desktop session.";
        };
        mode = lib.mkOption {
          type = lib.types.addCheck lib.types.str (value: value != "");
          description = "Monitor mode, including refresh rate when supported.";
        };
        scale = lib.mkOption {
          type = lib.types.addCheck lib.types.number (value: value > 0);
          description = "Monitor scale factor.";
        };
      };
    }
  );
in
{
  den.aspects.profiles.desktop.base.homeManager =
    { config, lib, ... }:
    let
      names = map (display: display.name) config.profiles.desktop.displays;
    in
    {
      config.assertions = [
        {
          assertion = builtins.length names == builtins.length (lib.unique names);
          message = "profiles.desktop.displays requires unique monitor names.";
        }
      ];
      options.profiles.desktop.displays = lib.mkOption {
        type = displayType;
        default = [ ];
        description = "Monitor modes and scale factors for the selected desktop session.";
      };
    };
}
