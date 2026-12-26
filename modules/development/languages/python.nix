{
  den.aspects.development.languages.python = {
    persistHome.directories = [ ".local/share/uv" ];

    hjem = { pkgs, ... }: {
      packages = with pkgs; [
        uv
      ];

      xdg.config.files =
        let
          generateToml = (pkgs.formats.toml { }).generate;
        in
        {
          "uv/uv.toml" = {
            generator = generateToml "uv";
            value = {
              pip.index-url = "https://mirrors.ustc.edu.cn/pypi/web/simple";
            };
          };
          "ruff/ruff.toml" = {
            generator = generateToml "ruff";
            value = {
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
        };
    };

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
      {
        home.packages = [ pkgs.playwright-driver.browsers ];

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
