{ den, ... }:
{
  den.aspects = {
    "programs.node.26-11".homeManager =
      { lib, options, ... }:
      let
        hasPnpm = lib.hasAttrByPath [
          "programs"
          "pnpm"
        ] options;
      in
      {
        config = lib.optionalAttrs hasPnpm {
          # npm owns the Node.js package as well as the user-level npmrc.
          # Use one Node.js version for both the runtime and npm CLI.
          programs.pnpm.enable = true;
        };
      };

    development.provides.node = {
      includes = [
        den.aspects."programs.node.26-11"
      ];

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
              userName = user.userName;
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
