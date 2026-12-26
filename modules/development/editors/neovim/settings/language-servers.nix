{ lib, ... }:
{
  den.aspects.development.editors.neovim.neovim-settings = {
    diagnostics = {
      enable = true;
      config = {
        virtual_lines.only_current_line = true;
        virtual_text = {
          prefix = "●";
          source = true;
          spacing = 4;
          severity.min = lib.generators.mkLuaInline "vim.diagnostic.severity.WARN";
        };
        float = {
          header = "";
          prefix = "";
          focusable = false;
          border = "rounded";
          source = true;
        };
        signs = true;
        severity_sort = true;
      };
    };

    # LazyVim owns save events and its per-buffer autoformat toggle.
    formatter.conform-nvim.setupOpts.format_on_save = null;
    lsp = {
      enable = true;
      formatOnSave = true;
      mappings.toggleFormatOnSave = null;

      servers.lua-language-server.settings.Lua = {
        runtime.version = "LuaJIT";
        format.enable = false;
        diagnostics = {
          disable = [
            "lowercase-global"
            "duplicate-set-field"
            "unused-function"
            "unused-local"
          ];
          globals = [ "vim" ];
        };
        workspace = {
          checkThirdParty = false;
          ignoreDir = [
            ".vscode"
            "node_modules"
          ];
        };
        telemetry.enable = false;
        codeLens.enable = true;
        completion.callSnippet = "Replace";
        doc.privateName = [ "^_" ];
        hint = {
          enable = true;
          setType = false;
          paramType = true;
          paramName = "Disable";
          semicolon = "Disable";
          arrayIndex = "Disable";
        };
      };
    };

    languages = {
      enableFormat = true;
      enableTreesitter = true;

      bash.enable = true;
      docker.enable = true;
      json.enable = true;
      json5.enable = true;
      lua.enable = true;
      markdown.enable = true;
      toml.enable = true;
      yaml.enable = true;
    };
  };
}
