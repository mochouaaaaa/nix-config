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
