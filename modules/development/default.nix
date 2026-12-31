{ den, lib, ... }:
let
  inherit (lib) types;
  inherit (den.lib.test) rejects evalAttribute;
in
{
  den.lib.defaultLanguages = [
    "nix"
    "go"
    "python"
    "rust"
    "node"
  ];

  den.attributes.vscode-extensions = {
    description = "VS Code extension packages.";
    type = types.package;
  };
  den.attributes.vscode-settings = {
    description = "VS Code settings fragments.";
    type = types.attrsOf types.anything;
  };

  den.attributes.emacs-settings = {
    description = "Emacs settings fragments.";
    type = types.attrsOf types.anything;
  };

  den.attributes.neovim-settings = {
    description = "NVF settings fragments contributed by enabled aspects.";
    type = types.attrsOf types.anything;
  };
  den.attributes.neovim-plugins = {
    description = "Nix packages keyed by lazy.nvim plugin name.";
    type = types.attrsOf types.package;
  };
  den.attributes.jetbrains-pkgs = {
    description = "JetBrains packages.";
    type = types.package;
  };

  den.aspects.development.languages =
    (lib.genAttrs den.lib.defaultLanguages (_: {
      includes = [
        den.aspects.development.editors.vscode
        den.aspects.development.editors.jetbrains
      ];
    }))
    // {
      selected =
        {
          languages ? den.lib.defaultLanguages,
          ...
        }:
        {
          includes = den.lib.selectAspects {
            path = [
              "development"
              "languages"
            ];
            enabled = languages;
            choices = den.lib.defaultLanguages;
          };
        };

    };

  den.aspects.development.editors = {
    vscode = {
      tests.test-rejects-vscode-extensions = {
        expr = rejects (evalAttribute "vscode-extensions" "bad");
        expected = true;
      };
      tests.test-rejects-vscode-settings = {
        expr = rejects (evalAttribute "vscode-settings" [ ]);
        expected = true;
      };
    };
    emacs.tests.test-rejects-emacs-settings = {
      expr = rejects (evalAttribute "emacs-settings" [ ]);
      expected = true;
    };
    neovim = {
      tests.test-rejects-neovim-settings = {
        expr = rejects (evalAttribute "neovim-settings" [ ]);
        expected = true;
      };
      tests.test-rejects-neovim-plugins = {
        expr = rejects (evalAttribute "neovim-plugins" { plugin = "bad"; });
        expected = true;
      };
    };
    jetbrains.tests.test-rejects-jetbrains-pkgs = {
      expr = rejects (evalAttribute "jetbrains-pkgs" "bad");
      expected = true;
    };
  };
}
