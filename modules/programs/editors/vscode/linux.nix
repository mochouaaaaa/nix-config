{
  # Shared Linux and WSL VS Code settings and extensions.
  den.aspects = {
    linux = {
      homeManager =
        {
          lib,
          pkgs,
          config,
          ...
        }:
        {

          xdg.mimeApps.defaultApplicationPackages = lib.optional (
            config.programs.vscode.package != null
          ) config.programs.vscode.package;

          programs.vscode.package = lib.mkDefault pkgs.vscode-fhs;
          programs.vscode.profiles.default = {
            userSettings = {
              "vscode-default-keybindings.removeOSKeybindings" = true;
              "vscode-default-keybindings.macOSKeybindings" = true;
              "qt-qml.doNotAskForQmllsDownload" = true;
              "qt-qml.qmlls.customExePath" = "${pkgs.kdePackages.qtdeclarative}/bin/qmlls";
            };
            extensions = [
              (pkgs.vscode-utils.buildVscodeMarketplaceExtension {
                mktplcRef = {
                  name = "vscode-default-keybindings";
                  publisher = "jbro";
                  version = "0.2.51";
                  hash = "sha256-SJ+YghLJMWqvNsvhMLLzyPgkAiy/g+WlobXBx0mUGLs=";
                };
              })
              (pkgs.vscode-utils.buildVscodeMarketplaceExtension {
                mktplcRef = {
                  name = "qt-qml";
                  publisher = "TheQtCompany";
                  version = "1.7.0";
                  hash = "sha256-QjfvZIcE4LcJU93YiYN/zykEluHtR7zVOwYiPL0k+cQ=";
                };
                meta.license = lib.licenses.gpl3Plus;
              })
            ];
          };
        };

    };

    wsl = {
      homeManager = _: {
        programs.vscode.package = null;
      };
    };

    preservation.includes = [
      ({ user }: {
        nixos =
          {
            lib,
            config,
            ...
          }:
          {
            profiles.preservation.users.${user.userName}.directories =
              lib.optionals config.home-manager.users.${user.userName}.programs.vscode.enable
                [
                  # vscode
                  ".vscode"
                  ".config/Code"
                  ".vscode-insiders" # open source
                  ".config/Code - Insiders"
                ];
          };
      })
    ];
  };
}
