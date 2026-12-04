{
  den.aspects.editors.vscode.vscode-settings =
    {
      config,
      ...
    }:
    let
      fontFamily = config.profiles.fonts.default or "Monaco Nerd Font";
    in
    [
      {
        "[json]" = {
          "editor.defaultFormatter" = "vscode.json-language-features";
          "editor.formatOnSave" = true;
        };

        "git.enableCommitSigning" = false;
        "git.enableSmartCommit" = false;

        "files.watcherExclude" = {
          "**/.direnv/**" = true;
          "**/.devenv/**" = true;
          "**/.venv/**" = true;
        };
        "files.exclude" = {
          "**/*.code-search" = true;
          "**/.direnv" = true;
          "**/.devenv" = true;
          "**/.venv" = true;
        };
        "explorer.excludeGitIgnore" = false;

        "workbench.sideBar.location" = "right";
        "workbench.iconTheme" = "vscode-icons";
        "workbench.colorTheme" = "One Dark Pro";
        "workbench.tree.indent" = 22;
        "workbench.list.smoothScrolling" = true;
        "workbench.tree.renderIndentGuides" = "always";

        "window.zoomLevel" = 1.6;

        "editor.emptySelectionClipboard" = false;
        "editor.mouseWheelZoom" = true;
        "editor.lineHeight" = 24;
        "editor.fontSize" = 18;
        "editor.fontFamily" = fontFamily;
        "editor.wordWrap" = "on";
        "editor.autoIndentOnPaste" = true;
        "editor.codeLensFontFamily" = fontFamily;
        "debug.console.fontFamily" = fontFamily;
        "debug.console.fontSize" = 15;
        "debug.console.historySuggestions" = false;
      }
    ];

  den.aspects.darwin.vscode-settings = [
    {
      "window.autoDetectColorScheme" = true;
      "workbench.preferredLightColorTheme" = "Default Light+";
      "workbench.preferredDarkColorTheme" = "One Dark Pro";
    }
  ];
}
