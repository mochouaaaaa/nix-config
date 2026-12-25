{
  # Shared Linux and WSL VS Code settings and extensions.
  den.aspects = {
    development.editors.vscode = {
      desktop-window-settings = [
        {
          id = "code";
          niri.workspace = 1;
        }
      ];

      vscode-settings =
        { pkgs, ... }:
        pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
          "vscode-default-keybindings.removeOSKeybindings" = true;
          "vscode-default-keybindings.macOSKeybindings" = true;
          # "qt-qml.doNotAskForQmllsDownload" = true;
          # "qt-qml.qmlls.customExePath" = "${pkgs.kdePackages.qtdeclarative}/bin/qmlls";
        };

      vscode-extensions =
        { pkgs, ... }:
        let
          inherit (pkgs.vscode-utils) buildVscodeMarketplaceExtension;
        in
        pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          (buildVscodeMarketplaceExtension {
            mktplcRef = {
              name = "vscode-default-keybindings";
              publisher = "jbro";
              version = "0.2.51";
              hash = "sha256-SJ+YghLJMWqvNsvhMLLzyPgkAiy/g+WlobXBx0mUGLs=";
            };
          })
        ];

      noctalia-templates.homeManager =
        {
          config,
          pkgs,
          lib,
          mylib,
          ...
        }:
        let
          vscode = config.programs.vscode;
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
        };

      hmLinux =
        {
          lib,
          config,
          ...
        }:
        {
          programs.vscode.profiles.default.mutableUserSettings = true;
          xdg.mimeApps.defaultApplicationPackages = lib.optional (
            config.programs.vscode.enable && config.programs.vscode.package != null
          ) config.programs.vscode.package;
          # programs.vscode.package = lib.mkDefault pkgs.vscode-fhs;
        };
    };

  };
}
