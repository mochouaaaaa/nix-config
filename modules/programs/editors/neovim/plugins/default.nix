{
  den.aspects = {
    editors.provides.neovim = {

      homeManager = { pkgs, ... }: {
        programs.neovim.plugins = with pkgs.vimPlugins; [
          blink-cmp
          markdown-preview-nvim
        ];
      };
    };
  };
}
