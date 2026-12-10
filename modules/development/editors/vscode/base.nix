{
  # Shared VS Code application settings and baseline extensions.
  den.aspects.development.editors.vscode = {

    persistHome.directories = [
      ".vscode"
      ".config/Code"
      ".vscode-insiders"
      # ".config/Code - Insiders"
    ];

    homeManager =
      {
        vscode-settings,
        vscode-extensions,
        lib,
        ...
      }:
      {
        programs.vscode = {
          mutableExtensionsDir = true;

          profiles.default = {
            enableMcpIntegration = true;
            userSettings = lib.mkMerge vscode-settings;
            extensions = lib.unique (lib.flatten vscode-extensions);
          };
        };
      };

    vscode-extensions = { pkgs, ... }: with pkgs.vscode-extensions;
      [
        ms-ceintl.vscode-language-pack-zh-hans
        usernamehw.errorlens
        eamodio.gitlens
        mhutchie.git-graph

        ms-vscode-remote.remote-ssh
        ms-vscode-remote.remote-ssh-edit
        ms-vscode-remote.vscode-remote-extensionpack
      ];
  };
}
