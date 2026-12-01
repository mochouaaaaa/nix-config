{ den, ... }:
{
  den.aspects = {

    development.provides.node = {
      includes = [
        den.aspects.hm-platforms
      ];

      persistHome.directories = [
        ".npm"
        ".yarn"
        ".local/share/pnpm"
      ];

      hmLinux = { lib, options, ... }: {
        programs = lib.optionalAttrs (options.programs ? pnpm) {
          pnpm.enable = true;
        };
      };

      homeManager = { pkgs, ... }: {
        home.packages = [ pkgs.deno ];

        programs = {
          vscode.profiles.default.extensions = with pkgs.vscode-extensions; [
            # js
            bradlc.vscode-tailwindcss
          ];
        };

        programs.neovim = {
          withNodeJs = true;
          plugins = with pkgs.vimPlugins; [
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
          extraPackages = with pkgs; [
            # js/ts
            vtsls
            typescript
            astro-language-server
            vue-language-server
          ];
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
      };
    };

  };
}
