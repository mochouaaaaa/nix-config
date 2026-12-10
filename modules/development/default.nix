{ den, lib, ... }:
{
  den.quirks.vscode-extensions.description = "Vscodeextension packages";
  den.quirks.vscode-settings.description = "Vscode settings attrsets";

  den.quirks.emacs-settings.description = "Emacs settings attrsets";

  den.quirks.neovim-plugins.description = "Neovim plugins packages";
  den.quirks.jetbrains-casks.description = "JetBrains applications on macOS";
  den.quirks.jetbrains-pkgs.description = "JetBrains packages";

  den.aspects.development.languages =
    (lib.genAttrs [ "nix" "go" "python" "rust" "node" ] (_: {
      includes = [
        den.aspects.development.editors.vscode
        den.aspects.development.editors.jetbrains
      ];
    }))
    // {
      selected =
        {
          languages ? [ ],
          ...
        }:
        {
          includes = map (language: den.aspects.development.languages.${language}) languages;
        };

    };
}
