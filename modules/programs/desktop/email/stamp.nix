{
  den.aspects.programs.desktop.email.stamp = {

    persistHome.directories = [
      ".config/goa-1.0"
      ".config/evolution"
      ".local/share/evolution"
    ];

    nixos = { pkgs, ... }: {
      services.gnome.gnome-online-accounts.enable = true;
      services.gnome.evolution-data-server.enable = true;
      environment.systemPackages = [
        pkgs.gnome-online-accounts-gtk
      ];
    };

    flatpak-apps = [
      {
        appId = "org.tabos.stamp";
        origin = "flathub";
        overrides.Context.filesystems = [
          "xdg-config/fcitx5/conf/classicui.conf:ro"
          "xdg-data/fcitx5/themes:ro"
        ];
      }
    ];

  };
}
