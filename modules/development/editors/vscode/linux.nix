{
  # Shared Linux and WSL VS Code settings and extensions.
  den.aspects = {
    development.editors.vscode = {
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
          # (buildVscodeMarketplaceExtension {
          #   mktplcRef = {
          #     name = "qt-qml";
          #     publisher = "TheQtCompany";
          #     version = "1.7.0";
          #     hash = "sha256-QjfvZIcE4LcJU93YiYN/zykEluHtR7zVOwYiPL0k+cQ=";
          #   };
          #   meta.license = lib.licenses.gpl3Plus;
          # })
        ];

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
