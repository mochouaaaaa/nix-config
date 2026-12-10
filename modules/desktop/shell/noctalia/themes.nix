{
  den.aspects.desktop.shell.noctalia = {

    vscode-settings = { lib, ... }: {
      "workbench.colorTheme" = lib.mkForce "NoctaliaTheme";
      "workbench.preferredLightColorTheme" = lib.mkForce "NoctaliaTheme";
      "workbench.preferredDarkColorTheme" = lib.mkForce "NoctaliaTheme";
    };

    homeManager =
      {
        pkgs,
        lib,
        config,
        mylib,
        ...
      }:
      let
        vscode = config.programs.vscode;
        # Keep the version in sync with the upstream vscode template's output path.
        vscodeThemeVersion = "0.0.5";
        vscodeThemeVsix =
          (pkgs.vscode-utils.fetchVsixFromVscodeMarketplace {
            name = "noctaliatheme";
            publisher = "Noctalia";
            version = vscodeThemeVersion;
            hash = "sha256-aTSk3yYkBw5GrD0CbRL2wo3SlBffzBTDe1pZoZa1URQ=";
          }).overrideAttrs
            (_: {
              name = "noctalia.noctaliatheme-${vscodeThemeVersion}.vsix";
            });
      in
      {
        # Let VS Code register and unpack a writable copy for Noctalia to update.
        home.activation.installNoctaliaVSCodeTheme = lib.mkIf (vscode.enable && vscode.package != null) (
          mylib.hm.dag.entryAfter [ "linkGeneration" ] ''
            extension_dir="$HOME/.vscode/extensions/noctalia.noctaliatheme-${vscodeThemeVersion}"
            theme_file="$extension_dir/themes/NoctaliaTheme-color-theme.json"
            if [[ ! -f "$extension_dir/package.json" || ! -w "$theme_file" ]]; then
              # A previous generation may have left a read-only symlink here.
              if [[ -L "$extension_dir" ]]; then
                run unlink "$extension_dir"
              fi
              run ${lib.getExe vscode.package} --install-extension ${vscodeThemeVsix} --force
            fi
          ''
        );

        profiles.rime.themes = {
          dark = "noctalia";
          light = "noctalia";
        };

        programs.yazi.theme = {
          flavor = {
            dark = "noctalia";
            light = "noctalia";
          };
        };

        programs.vicinae = {
          settings = {
            theme = {
              light = {
                name = lib.mkForce "noctalia";
              };
              dark = {
                name = lib.mkForce "noctalia";
              };
            };
            launcher_window = {
              opacity = lib.mkForce 0.68;
            };
          };
        };

        programs.bat.config = {
          theme = "noctalia";
        };
        xdg.configFile."bat/themes".enable = false;

        programs.btop.settings = {
          color_theme = "noctalia";
          theme_background = true;
        };

        programs.zsh.initContent = ''
          source ${config.xdg.configHome}/fzf/themes/noctalia.sh
        '';

        programs.kitty.extraConfig = lib.mkAfter ''
          include themes/noctalia.conf
        '';

        programs.helix.settings = {
          theme = "noctalia";
        };

        programs.zed-editor.userSettings = {
          theme = {
            light = "Noctalia Light";
            dark = "Noctalia Dark";
          };
        };

        programs.emacs.extraConfig = lib.optionalString config.programs.emacs.enable ''
          (add-to-list 'custom-theme-load-path "~/.emacs.d/themes/")
          (load-theme 'noctalia t)
        '';

        # xdg = {
        # dataFile = {
        #   "fcitx5/themes/Matugen" =
        #     let
        #       fictx5-matugen = pkgs.stdenv.mkDerivation {
        #         name = "fcitx5-matugen-theme";
        #
        #         src = pkgs.fetchFromGitHub {
        #           owner = "StatIndet";
        #           repo = "fcitx5-matugen-theme";
        #           rev = "main";
        #           sha256 = "sha256-1tbzTtYqJyDGu5Yyc+QxgqBRm3HWnDucHUuPaeMVk+M=";
        #         };
        #
        #         unpackPhase = false;
        #
        #         installPhase = ''
        #           mkdir -p $out/share/fcitx5/themes
        #           cp -r $src/templates $out/share/fcitx5/themes
        #         '';
        #       };
        #     in
        #     {
        #       source = "${fictx5-matugen}/share/fcitx5/themes";
        #       recursive = true;
        #     };
        # };
        # configFile = {
        #   "noctalia/templates.toml".source =
        #     let
        #       settingsFormat = pkgs.formats.toml { };
        #
        #       settings = {
        #         theme = {
        #           templates = {
        #             enable_builtin_templates = true;
        #             enable_community_templates = true;
        #
        #             user =
        #               let
        #                 fcitx5-theme = "~/.local/share/fcitx5/themes/Matugen";
        #               in
        #               {
        #                 fcitx5_theme = {
        #                   input_path = "${fcitx5-theme}/templates/theme.conf";
        #                   output_path = "${fcitx5-theme}/theme.conf";
        #                   index = 10;
        #                 };
        #                 fcitx5_panel = {
        #                   input_path = "${fcitx5-theme}/templates/panel.svg";
        #                   output_path = "${fcitx5-theme}/panel.svg";
        #                   index = 20;
        #                 };
        #                 fcitx5_highlight = {
        #                   input_path = "${fcitx5-theme}/templates/highlight.svg";
        #                   output_path = "${fcitx5-theme}/highlight.svg";
        #                   index = 30;
        #                 };
        #                 fcitx5_radio = {
        #                   input_path = "${fcitx5-theme}/templates/radio.svg";
        #                   output_path = "${fcitx5-theme}/radio.svg";
        #                   index = 40;
        #                 };
        #                 fcitx5_arrow = {
        #                   input_path = "${fcitx5-theme}/templates/arrow.svg";
        #                   output_path = "${fcitx5-theme}/arrow.svg";
        #                   index = 50;
        #                   post_hook = "busctl --user call org.fcitx.Fcitx5 /controller org.fcitx.Fcitx.Controller1 ReloadAddonConfig s classicui";
        #                 };
        #               };
        #
        #           };
        #         };
        #       };
        #     in
        #     settingsFormat.generate "templates.toml" settings;
        # };
        # };

        programs.noctalia = {
          settings = {
            theme = {
              custom_palette = "summer-scene-light-fs";
              mode = "auto";
              pure_black_dark = true;
              source = "wallpaper";
              wallpaper_scheme = "m3-fruit-salad";
              templates = {
                builtin_ids = [
                  "gtk3"
                  "gtk4"
                  "kcolorscheme"
                  "qt"
                ]
                ++ lib.optional config.programs.alacritty.enable "alacritty"
                ++ lib.optional config.programs.cava.enable "cava"
                ++ lib.optional config.programs.kitty.enable "kitty"
                ++ lib.optional config.programs.wezterm.enable "wezterm"
                ++ lib.optional config.programs.btop.enable "btop";
                community_ids = [
                  "feishin"
                  "spicetify"
                  "pywalfox"
                  "telegram"
                  "steam"
                  "fcitx5"
                ]
                ++ lib.optional config.programs.codex.enable "codex"
                ++ lib.optional config.programs.antigravity-cli.enable "antigravity"
                ++ lib.optional config.programs.chromium.enable "chromium"
                ++ lib.optional config.programs.yazi.enable "yazi"
                ++ lib.optional config.programs.lazygit.enable "lazygit"
                ++ lib.optional config.programs.lazydocker.enable "lazydocker"
                ++ lib.optional config.programs.fzf.enable "fzf"
                ++ lib.optional config.programs.bat.enable "bat"
                ++ lib.optional config.programs.eza.enable "eza"
                ++ lib.optional config.programs.thunderbird.enable "thunderbird"
                ++ lib.optional config.programs.vicinae.enable "vicinae"
                ++ lib.optional config.programs.zed-editor.enable "zed"
                ++ lib.optional config.programs.vscode.enable "vscode"
                ++ lib.optional config.programs.obsidian.enable "obsidian"
                ++ lib.optional config.programs.discord.enable "discord"
                ++ lib.optional config.programs.obs-studio.enable "obs";
              };
            };
          };
        };
      };
  };
}
