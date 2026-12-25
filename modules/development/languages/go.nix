{
  den.aspects.development.languages.go = {
    homeManager =
      {
        config,
        ...
      }:
      {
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
      };

    neovim-settings = {
      languages.go = {
        enable = true;
        format.enable = true;
      };

      lsp.servers.gopls.settings.gopls = {
        experimentalPostfixCompletions = true;
        gofumpt = true;
        staticcheck = true;
        usePlaceholders = true;
        completeUnimported = true;
        semanticTokens = true;
        directoryFilters = [
          "-.git"
          "-.vscode"
          "-.idea"
          "-.vscode-test"
          "-node_modules"
        ];
        codelenses = {
          gc_details = false;
          generate = true;
          regenerate_cgo = true;
          run_govulncheck = true;
          test = true;
          tidy = true;
          upgrade_dependency = true;
          vendor = true;
        };
        hints = {
          assignVariableTypes = true;
          compositeLiteralFields = true;
          compositeLiteralTypes = true;
          constantValues = true;
          functionTypeParameters = true;
          parameterNames = true;
          rangeVariableTypes = true;
        };
        analyses = {
          fieldalignment = true;
          nilness = true;
          unusedparams = true;
          unusedwrite = true;
        };
      };
    };

    desktop-window-settings = [
      {
        id = "jetbrains-goland";
        niri.workspace = 1;
      }
    ];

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
  };
}
