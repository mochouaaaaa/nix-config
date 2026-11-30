{ den, ... }:
{
  den.aspects = {

    development.provides.node = {
      includes = [
        den.aspects.hm-platforms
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

    # Preserve global package-manager state only when installed through Home Manager.
    # Project-local Node.js runtimes are intentionally not inferred here.
    preservation.includes = [
      (
        { user }:
        {
          nixos =
            {
              lib,
              pkgs,
              config,
              ...
            }:
            let
              inherit (user) userName;
              homeConfig = config.home-manager.users.${userName};
              homePackages = homeConfig.home.packages;
              pnpm = homeConfig.programs.pnpm;
            in
            {
              profiles.preservation.users.${userName}.directories =
                lib.optionals (lib.elem pkgs.nodejs homePackages) [ ".npm" ]
                ++ lib.optionals (lib.elem pkgs.yarn homePackages) [ ".yarn" ]
                ++ lib.optionals pnpm.enable [ ".local/share/pnpm" ];
            };
        }
      )
    ];
  };
}
