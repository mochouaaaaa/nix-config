{

  den.aspects.development.languages.go = {
    homeManager = { config, pkgs, ... }: {
      programs.go = {
        enable = true;
        env =
          let
            goPath = "${config.xdg.userDirs.projects}/golang";
          in
          {
            GOPATH = goPath;
            GOBIN = "${goPath}/bin";
            GOMODCACHE = "${goPath}/pkg/mod";
            # GOENV = "${goPath}/env";
            GOPROXY = "https://goproxy.cn,direct";
            GOSUMDB = "sum.golang.google.cn";
            GOTELEMETRY = "off";
            # GOTELEMETRYDIR = "${goPath}/telemetry";
          };
      };

      home.packages = with pkgs; [
        gcc
        gopls
        gofumpt
        delve
        golangci-lint
      ];

    };

    jetbrains-casks = [ "goland" ];
    jetbrains-pkgs = { pkgs, ... }: [ pkgs.goland ];
    vscode-settings = [
      {
        "go.useLanguageServer" = true;
        "[go]" = {
          "editor.formatOnSave" = true;
          "editor.codeActionsOnSave" = {
            "source.organizeImports" = "explicit";
          };
        };
      }
    ];
    vscode-extensions = { pkgs, ... }: [ pkgs.vscode-extensions.golang.go ];
    neovim-plugins = { pkgs, ... }: with pkgs.vimPlugins;
      [
        (nvim-treesitter.withPlugins (p: [
          p.go
          p.gomod
          p.gowork
          p.gosum
        ]))
      ];

  };

}
