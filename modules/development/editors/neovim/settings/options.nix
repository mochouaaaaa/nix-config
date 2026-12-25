{
  den.aspects.development.editors.neovim.neovim-settings = {
    globals = {
      mapleader = " ";
      maplocalleader = " ";
      max_file = {
        size = 100 * 1024 * 1024;
        lines = 10000;
      };
      ui_notifications_enabled = true;
      loaded_ruby_provider = 0;
      loaded_perl_provider = 0;
      lazyvim_prettier_needs_config = false;
    };

    # LazyVim sets its own defaults later. Keep overrides for those in config.options.
    options = {
      autoindent = true;
      autoread = true;
      backup = false;
      writebackup = false;
      swapfile = false;
      undofile = true;
      fileencodings = "utf-8,gbk,gb18030,gb2312,ucs-bom,cp936,big5,euc-jp,euc-kr";
      wildoptions = "pum";
      winborder = "rounded";
      winblend = 0;
      showcmd = false;
      cmdheight = 0;
      history = 1000;
      wildignorecase = true;
      timeout = true;
      ttimeoutlen = 50;
    };
  };
}
