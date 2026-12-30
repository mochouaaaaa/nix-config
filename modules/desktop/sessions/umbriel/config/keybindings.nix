{
  den.aspects.desktop.sessions.umbriel.homeManager = {

    programs.umbriel.settings = {
      overview = {
        shortcuts = true;
        shortcut_keys = "asdfghjklqwertyuiopzxcvbnm";
      };
      scratchpad = [
        {
          name = "music";
        }
        {
          name = "tg";
          spawn_when_empty = "materialgram";
          hide_when_empty = true;
        }
        {
          name = "wechat";
          spawn_when_empty = "flatpak run com.tencent.WeChat";
        }
        {
          name = "matrix";
        }
      ];
      keybinds = {
        # Leave Mod+R unbound for applications using Super as their accelerator.

        # Applications and session
        "Mod+Q" = {
          action = "window-close";
          repeat = false;
        };
        "Mod+Escape" = "session-quit";
        "Mod+Ctrl+Q" = {
          action = "spawn loginctl lock-session";
          repeat = false;
        };

        # Terminal and file manager
        "Mod+Ctrl+T" = "spawn kitty --single-instance --listen-on=unix:$XDG_RUNTIME_DIR/kitty";
        "Mod+Ctrl+E" = "spawn luciole";

        # Window state
        "Mod+Ctrl+F" = {
          action = "window-toggle-floating";
          repeat = false;
        };
        "Ctrl+Alt+Return" = {
          action = "window-toggle-fullscreen";
          repeat = false;
        };

        # Focus: preserve the existing ALT+HJKL compositor navigation.
        "Alt+H" = "window-focus-left";
        "Alt+J" = "workspace-next";
        "Alt+K" = "workspace-previous";
        # "Alt+J" = "window-focus-down";
        # "Alt+K" = "window-focus-up";
        "Alt+L" = "window-focus-right";

        # Move and resize
        # Umbriel uses primary extent for column width and secondary extent for row height.
        "Mod+Shift+H" = "window-modify-primary-extent -0.02";
        "Mod+Shift+L" = "window-modify-primary-extent +0.02";
        "Mod+Shift+K" = "window-modify-secondary-extent +0.02";
        "Mod+Shift+J" = "window-modify-secondary-extent -0.02";

        # Swap windows
        "Ctrl+Alt+Left" = "window-swap-left";
        "Ctrl+Alt+Right" = "window-swap-right";
        "Ctrl+Alt+Up" = "window-swap-up";
        "Ctrl+Alt+Down" = "window-swap-down";

        "Mod+g" = {
          action = "overview-toggle spread";
          repeat = false;
        };
        # Layout switching: scrolling -> dwindle -> master -> stacking.
        "Mod+Tab" = "workspace-set-layout toggle scrolling dwindle master stacking";

        # Window switching
        "Alt+Tab" = "window-focus-next";

        # Scrolling layout extent
        "Ctrl+Shift+R" = "window-cycle-primary-extent";

        # Workspaces
        # `1` as a positional argument means a workspace name. Use `--index`
        # here so these bindings address the numbered workspaces.
        "Mod+1" = "workspace-switch --index 1";
        "Mod+2" = "workspace-switch --index 2";
        "Mod+3" = "workspace-switch --index 3";
        "Mod+4" = "workspace-switch --index 4";
        "Mod+5" = "workspace-switch --index 5";
        "Mod+6" = "workspace-switch --index 6";

        "Mod+Shift+1" = "window-move-to-workspace --index 1";
        "Mod+Shift+2" = "window-move-to-workspace --index 2";
        "Mod+Shift+3" = "window-move-to-workspace --index 3";
        "Mod+Shift+4" = "window-move-to-workspace --index 4";
        "Mod+Shift+5" = "window-move-to-workspace --index 5";
        "Mod+Shift+6" = "window-move-to-workspace --index 6";

        # Scratchpads
        "Mod+Ctrl+2" = "scratchpad-toggle tg";
        "Mod+Ctrl+3" = "scratchpad-toggle wechat";
        "Mod+Ctrl+4" = "scratchpad-toggle matrix";
        "Mod+Ctrl+1" = "scratchpad-toggle music";

        # Media and volume
        "XF86AudioRaiseVolume" = {
          action = "spawn noctalia msg volume-up";
          allow_when_locked = true;
        };
        "XF86AudioLowerVolume" = {
          action = "spawn noctalia msg volume-down";
          allow_when_locked = true;
        };
        "XF86AudioMute" = {
          action = "spawn noctalia msg volume-mute";
          allow_when_locked = true;
          repeat = false;
        };
        "XF86AudioNext" = {
          action = "spawn noctalia msg media next";
          allow_when_locked = true;
        };
        "XF86AudioPlay" = {
          action = "spawn noctalia msg media toggle";
          allow_when_locked = true;
        };
        "XF86AudioPrev" = {
          action = "spawn noctalia msg media previous";
          allow_when_locked = true;
        };
        # Brightness
        "XF86MonBrightnessUp" = {
          action = "spawn noctalia msg brightness-up";
          allow_when_locked = true;
        };
        "XF86MonBrightnessDown" = {
          action = "spawn noctalia msg brightness-down";
          allow_when_locked = true;
        };

      };
    };
  };
}
