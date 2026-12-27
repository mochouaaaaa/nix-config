{
  den.aspects.development.languages.python = {
    persistHome.directories = [ ".local/share/uv" ];

    neovim-settings = {
      withPython3 = true;
      python3Packages = [ "pynvim" ];
      globals.lazyvim_python_lsp = "ty";
      languages.python = {
        enable = true;
        lsp.servers = [ "ty" ];
        format.type = [ "ruff" ];
      };
      lsp = {
        presets.ruff.enable = true;
        servers.ty.settings.ty = {
          diagnosticMode = "workspace";
          inlayHints = {
            variableTypes = true;
            callArgumentNames = true;
          };
        };
      };
    };

    homeManager =
      {
        pkgs,
        lib,
        ...
      }:
      let
        generateToml = (pkgs.formats.toml { }).generate;
      in
      {
        home.packages = with pkgs; [
          uv
          playwright-driver.browsers
        ];

        xdg.configFile = {
          "uv/uv.toml".source = generateToml "uv.toml" {
            pip.index-url = "https://mirrors.ustc.edu.cn/pypi/web/simple";
          };
          "ruff/ruff.toml".source = generateToml "ruff.toml" {
            line-length = 120;
            per-file-ignores = {
              "__init__.py" = [ "F401" ];
            };
            indent-width = 4;
            lint = {
              select = [
                "E4"
                "E7"
                "E9"
                "F"
                "C90"
              ];
              ignore = [
                "E402"
                "F403"
                "F405"
              ];
              fixable = [ "ALL" ];
              unfixable = [ ];
              dummy-variable-rgx = "^(_+|(_+[a-zA-Z0-9_]*[a-zA-Z0-9]+?))$";
            };
            format = {
              exclude = [ "*.pyi" ];
              quote-style = "double";
              indent-style = "space";
              skip-magic-trailing-comma = false;
              line-ending = "auto";
              docstring-code-format = false;
              docstring-code-line-length = "dynamic";
            };
          };
        };

        programs.zsh.envExtra = lib.mkAfter ''
          export PLAYWRIGHT_BROWSERS_PATH="${pkgs.playwright-driver.browsers}";
          export PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD="1";
        '';
      };

    vscode-extensions =
      { pkgs, ... }:
      let
        inherit (pkgs.vscode-utils) buildVscodeMarketplaceExtension;
      in
      with pkgs.vscode-extensions;
      [
        ms-python.python
        ms-python.pylint
        ms-python.debugpy
        batisteo.vscode-django
        (buildVscodeMarketplaceExtension {
          mktplcRef = {
            name = "ty";
            publisher = "astral-sh";
            version = "2026.100.0";
            hash = "sha256-tDwUL4gcNbIhDoRIZIKVtqrIAF7MJ7Cjizb0sJNNeZI=";
          };
        })
      ];

    desktop-window-settings = [
      {
        id = "jetbrains-pycharm";
        niri.workspace = 1;
      }
    ];

    jetbrains-pkgs = { pkgs, ... }: [ pkgs.pycharm ];
  };
}
