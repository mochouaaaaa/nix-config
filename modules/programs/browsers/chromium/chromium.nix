{
  den.aspects = {
    programs.browsers.chromium = {
      desktop-window-settings = [
        {
          id = "chromium";
          niri.workspace = 2;
        }
        {
          id = "chromium-browser";
          niri.workspace = 2;
          niri.effects.opacity = 0.85;
        }
        {
          id = "chromium-browser";
          title = "雀魂麻将 - Chromium";
          floating = true;
        }
      ];

      noctalia-templates = {
        community_ids = [ "chromium" ];
      };

      persistHome.directories = [
        ".config/chromium"
        ".cache/chromium"
        ".config/google-chrome"
        ".cache/google-chrome"
      ];

      homeManager = {
        programs.chromium = {
          enable = true;
          extensions = [
            { id = "padekgcemlokbadohgkifijomclgjgif"; } # Proxy SwitchyOmega
            { id = "bkdgflcldnnnapblkhphbgpggdiikppg"; } # duckduckgo
            { id = "ffabmkklhbepgcgfonabamgnfafbdlkn"; } # gzip github
            { id = "cjpalhdlnbpafiamejdnhcphjbkeiagm"; } # ublock origin
            { id = "immpkjjlgappgfkkfieppnmlhakdmaab"; } # imagus
            { id = "dbepggeogbaibhgnhhndojpepiihcmeb"; } # Vimium
            { id = "dhdgffkkebhmkfjojejmpbldmpobfkfo"; } # tampermonkey
            { id = "bpoadfkcbjbfhfodiogcnhhhpibjhbnh"; } # 沉浸式翻译
            { id = "bbbiejemhfihiooipfcjmjmbfdmobobp"; } # BewlyBewly
            { id = "pkgccpejnmalmdinmhkkfafefagiiiad"; } # 前端助手
            { id = "lcbjdhceifofjlpecfpeimnnphbcjgnc"; } # xBrowserSync
          ];

          commandLineArgs = [
            "--ozone-platform=wayland"
            "--lang=zh-CN"
          ];
        };
      };
    };

    programs.browsers.chromium.hmDarwin = { lib, ... }: {
      programs.chromium.enable = lib.mkForce false;
    };

    desktop.sessions.kde.homeManager = { pkgs, ... }: {
      programs.chromium = {
        nativeMessagingHosts = [
          pkgs.kdePackages.plasma-browser-integration
        ];
        commandLineArgs = [
          "--password-store=kde"
          "--enable-wayland-ime"
          "--wayland-text-input-version=3"
        ];
      };
    };

  };
}
