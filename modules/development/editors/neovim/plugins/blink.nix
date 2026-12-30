{
  den.aspects.development.editors.neovim = {
    neovim-plugins = { pkgs, ... }: {
      "nvim-lspconfig" = pkgs.vimPlugins.nvim-lspconfig;
      "blink.cmp" = pkgs.vimPlugins.blink-cmp;
      "blink.compat" = pkgs.vimPlugins.blink-compat;
      LuaSnip = pkgs.vimPlugins.luasnip;
      inherit (pkgs.vimPlugins) friendly-snippets;
    };
  };
}
