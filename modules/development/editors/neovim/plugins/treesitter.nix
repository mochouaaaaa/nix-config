{
  den.aspects.development.editors.neovim.neovim-settings = { pkgs, ... }: {
    treesitter = {
      enable = true;
      fold = true;
      textobjects.enable = true;

      # Language aspects supply their own parsers through languages.enableTreesitter.
      grammars = with pkgs.vimPlugins.nvim-treesitter.grammarPlugins; [
        diff
        json5
        latex
        luadoc
        luap
        printf
        regex
        xml
      ];
    };

  };
}
