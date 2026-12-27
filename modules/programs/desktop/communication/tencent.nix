{
  den.aspects.programs.desktop.communication.tencent = {
    desktop-window-settings = [
      {
        id = "wemeetapp";
        floating = true;
        niri.workspace = 4;
      }
      {
        id = "Bytedance-feishu";
        niri.workspace = 4;
      }
      {
        id = "org.gnome.Fractal";
        hyprland.workspace = "special:matrix";
      }
      {
        umbriel.window_rule = {
          match.app_id = "^org[.]gnome[.]Fractal$";
          default_scratchpad = "matrix";
          default_focused = true;
        };
      }
      {
        id = "com.alibabainc.dingtalk";
        floating = true;
        hyprland.workspace = "special:wechat";
        niri.workspace = 4;
      }
      {
        id = "dingtalk";
        hyprland.workspace = "special:wechat";
      }
      {
        umbriel.window_rule = {
          match.app_id = "^(com[.]alibabainc[.]dingtalk|dingtalk)$";
          default_scratchpad = "wechat";
          default_focused = true;
        };
      }
      {
        id = "wechat";
        niri.workspace = 4;
      }
    ];

    persistHome.directories = [
      ".local/share/fractal"
      ".cache/fractal"
    ];

    flatpak-apps = [
      {
        appId = "com.tencent.WeChat";
        origin = "flathub";
      }
      {
        appId = "com.dingtalk.DingTalk";
        origin = "flathub";
        overrides.Context.sockets = [
          "x11"
          "!fallback-x11"
        ];
      }
    ];

    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          fractal
          # nur.repos.so1ve.dingtalk
          feishu
          # wechat-uos
          wemeet
        ];
      };
  };

}
