{ den, lib, ... }:
{
  den.lib.defaultLanguages = [
    "nix"
    "go"
    "python"
    "rust"
    "node"
  ];

  den.quirks.vscode-extensions.description = "Vscodeextension packages";
  den.quirks.vscode-settings.description = "Vscode settings attrsets";

  den.quirks.emacs-settings.description = "Emacs settings attrsets";

  den.quirks.neovim-settings.description = "NVF vim settings contributed by enabled aspects.";
  den.quirks.neovim-plugins.description = "Nix packages keyed by lazy.nvim plugin name.";
  den.quirks.jetbrains-pkgs.description = "JetBrains packages";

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
}
