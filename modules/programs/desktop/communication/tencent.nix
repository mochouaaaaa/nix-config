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
          match.app_id = "^(wechat|com[.]alibabainc[.]dingtalk|dingtalk)$";
          default_scratchpad = "wechat";
          default_focused = true;
        };
      }
      {
        hyprland.launch = {
          workspace = "special:wechat";
          command = "flatpak run com.tencent.WeChat";
        };
      }
      {
        id = "wechat";
        niri.effects.on-xdg-activate = "set-urgent";
        hyprland.workspace = "special:wechat";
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
        overrides = {
          Context = {
            # Home Manager supplies this file inside the sandbox; a host mount would shadow it.
            filesystems = [ "!xdg-config/fcitx5/conf/classicui.conf" ];
            sockets = [
              "wayland"
              "!x11"
              "!fallback-x11"
            ];
          };
          Environment = {
            QT_QPA_PLATFORM = "wayland";
            QT_IM_MODULE = "fcitx";
            GTK_IM_MODULE = "fcitx";
          };
        };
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

    noctalia-templates.homeManager =
      {
        config,
        pkgs,
        lib,
        ...
      }:
      let
        theme = "fcitx5/themes/noctalia/theme.conf";
        source = "${config.xdg.dataHome}/${theme}";
        target = "${config.home.homeDirectory}/.var/app/com.tencent.WeChat/data/${theme}";
        sync = pkgs.writeShellApplication {
          name = "wechat-fcitx5-theme";
          runtimeInputs = [
            pkgs.coreutils
            pkgs.diffutils
            pkgs.gnused
          ];
          text = ''
            src=${lib.escapeShellArg source}
            dst=${lib.escapeShellArg target}
            mkdir -p "$(dirname "$dst")"
            tmp=$(mktemp "$dst.XXXXXX")
            trap 'rm -f "$tmp"' EXIT
            # Qt needs padding inside the two-pixel border to draw a solid candidate panel.
            sed -E '/^\[InputPanel\/Background\/Margin\]$/,/^\[/s/^(Left|Right|Top|Bottom)=[0-9]+$/\1=4/' "$src" > "$tmp"
            if [[ -s "$tmp" ]] && ! cmp -s "$tmp" "$dst"; then
              mv -fT "$tmp" "$dst"
            fi
          '';
        };
      in
      {
        # The Qt client looks up its theme in the Flatpak-private config directory.
        home.file.".var/app/com.tencent.WeChat/config/fcitx5/conf/classicui.conf" =
          lib.mkIf (config.xdg.configFile ? fcitx5)
            {
              source = "${config.xdg.configFile.fcitx5.source}/conf/classicui.conf";
            };

        systemd.user.paths.wechat-fcitx5-theme = {
          Unit.Description = "Watch the Noctalia Fcitx5 theme for WeChat";
          Path.PathChanged = source;
          Install.WantedBy = [ "default.target" ];
        };
        systemd.user.services.wechat-fcitx5-theme = {
          Unit = {
            Description = "Sync the Noctalia Fcitx5 theme to WeChat";
            ConditionFileNotEmpty = source;
          };
          Service = {
            Type = "oneshot";
            ExecStart = lib.getExe sync;
          };
          Install.WantedBy = [ "default.target" ];
        };
      };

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
