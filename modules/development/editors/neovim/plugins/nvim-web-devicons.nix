{
  den.aspects.development.editors.neovim = {
    neovim-plugins = { pkgs, ... }: {
      nvim-web-devicons = pkgs.vimPlugins.nvim-web-devicons;
    };
    neovim-settings = {
      visuals.nvim-web-devicons.enable = true;
    };
  };
}
