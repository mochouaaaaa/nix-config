{
  den.aspects.development.languages.node = {
    persistHome.directories = [
      ".npm"
      ".yarn"
      ".local/share/pnpm"
    ];

    neovim-settings = { pkgs, ... }: {
      withNodeJs = true;
      treesitter.grammars = with pkgs.vimPlugins.nvim-treesitter.grammarPlugins; [
        html
        jsdoc
        tsx
      ];
      globals.lazyvim_ts_lsp = "vtsls";
      languages = {
        astro.enable = pkgs.stdenv.hostPlatform.isLinux;
        typescript.enable = true;
        vue.enable = true;
      };
    };

    hmLinux =
      {
        lib,
        options,
        ...
      }:
      {
        programs = lib.optionalAttrs (options.programs ? pnpm) {
          pnpm.enable = true;
        };

        home.file.".npmrc".text = "registry=https://registry.npmmirror.com\n";
      };

    vscode-extensions = { pkgs, ... }: [ pkgs.vscode-extensions.bradlc.vscode-tailwindcss ];
  };
}
