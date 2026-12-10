{

  den.aspects.development.languages.python = {
    persistHome.directories = [ ".local/share/uv" ];

    homeManager = { pkgs, lib, ... }: {
      programs.neovim = {
        withPython3 = true;
        extraPython3Packages = ps: [
          ps.pynvim
        ];
      };

      home.packages = [
        pkgs.playwright-driver.browsers
      ];

      programs.zsh.envExtra = lib.mkAfter ''
        export PLAYWRIGHT_BROWSERS_PATH="${pkgs.playwright-driver.browsers}";
        export PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD="1";
      '';

      programs = {
        ty = {
          enable = true;
        };
        ruff = {
          enable = true;
          settings = {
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
        uv = {
          enable = true;
          settings = {
            pip.index-url = "https://mirrors.ustc.edu.cn/pypi/web/simple";
          };
        };
      };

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

    neovim-plugins = { pkgs, ... }: with pkgs.vimPlugins;
      [
        (nvim-treesitter.withPlugins (p: [
          # p.python
          p.ninja
          p.rst
        ]))
      ];

    jetbrains-casks = [ "pycharm" ];
    jetbrains-pkgs = { pkgs, ... }: [ pkgs.pycharm ];

  };

}
