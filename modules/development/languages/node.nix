{ den, ... }:
{

  den.aspects.languages.node = {
    includes = [ den.aspects.hm-platforms ];

    persistHome.directories = [
      ".npm"
      ".yarn"
      ".local/share/pnpm"
    ];

    homeManager = { pkgs, ... }: {
      programs.neovim = {
        withNodeJs = true;
        initLua = ''
          vim.lsp.config("vtsls", {
            filetypes = {
              "javascript",
              "javascriptreact",
              "typescript",
              "typescriptreact",
            },
          })

          vim.lsp.enable("vtsls")
        '';
      };

      home.packages = with pkgs; [
        deno
        vtsls
        typescript
        astro-language-server
        vue-language-server
      ];
    };

    hmLinux = { lib, options, ... }: {
      programs = lib.optionalAttrs (options.programs ? pnpm) {
        pnpm.enable = true;
      };
    };

    vscode-extensions = { pkgs, ... }: [ pkgs.vscode-extensions.bradlc.vscode-tailwindcss ];
    neovim-plugins = { pkgs, ... }: with pkgs.vimPlugins;
      [
        (nvim-treesitter.withPlugins (p: [
          p.javascript
          p.typescript
          p.astro
          p.tsx
          p.vue
          p.html
          p.css
        ]))
      ];
  };
}
