{ den, ... }:
{
  den.quirks.vscode-extensions.description = "Editor extension packages";
  den.quirks.vscode-settings.description = "Editor settings attrsets";
  den.quirks.neovim-plugins.description = "Neovim plugins packages";
  den.quirks.jetbrains-pkgs.description = "JetBrains packages";

  den.aspects.development.languages =
    {
      languages ? [ ],
      ...
    }:
    {
      includes = [
        den.aspects.development.editors.vscode
        den.aspects.development.editors.jetbrains
      ]
      ++ map (language: den.aspects.languages.${language}) languages;
    };
}
