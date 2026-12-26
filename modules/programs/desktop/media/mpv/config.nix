{
  den.aspects = {
    programs.desktop.media.mpv = {
      desktop-window-settings = [
        {
          id = "mpv";
          niri.effects.variable-refresh-rate = true;
        }
        {
          id = [
            "mpv"
            "swayimg"
          ];
          floating = true;
          size = {
            width = 0.86;
            height = 0.86;
          };
        }
      ];

      hmLinux =
        {
          pkgs,
          config,
          ...
        }:
        {
          programs = {
            mpv = {
              enable = true;

              defaultProfiles = [ "gpu-hq" ];
              config = {
                osc = "no";
              };
              bindings = {
                WHEEL_LEFT = "seek 30";
                WHEEL_RIGHT = "seek -30";
                UP = "add volume +5";
                DOWN = "add volume -5";
              };
              extraInput = ''
                esc         quit                        #! Quit
              '';
              scripts = [
                pkgs.mpvScripts.modernz
                pkgs.mpvScripts.mpris
              ];
            };
            swayimg = {
              enable = true;
              initLua = ''
                swayimg.gallery.on_key("Delete", function()
                  local image = swayimg.gallery.get_image()
                  os.remove(image.path)
                  swayimg.text.set_status("已删除: " .. image.path)
                end)

                local function switch_image(delta)
                  local dir = delta > 0 and "next" or "prev"
                  swayimg.viewer.open(dir)
                end

                swayimg.viewer.default_scale = "fill"

                swayimg.viewer.on_key("j", function()
                  switch_image(1)
                end)

                swayimg.viewer.on_key("k", function()
                  switch_image(-1)
                end)
              '';
            };
          };
          xdg.mimeApps.defaultApplicationPackages = [
            config.programs.mpv.package
            config.programs.swayimg.package
          ];
        };
    };

  };
}
