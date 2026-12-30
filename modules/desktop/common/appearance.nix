{
  den.aspects.desktop.user.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.glib.bin ];
    home.sessionSearchVariables.XDG_DATA_DIRS = [
      "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
    ];

    # 4K 显示器 DPI（仅对 X11/XWayland 应用有效）
    xresources.properties = {
      "Xft.dpi" = 150;
      "*.dpi" = 150;
    };

    home.preferXdgDirectories = true;

    # 不用 GTK 主题引擎
    gtk.enable = false;
  };
}
