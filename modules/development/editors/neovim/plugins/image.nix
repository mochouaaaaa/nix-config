{
  den.aspects.development.editors.neovim.neovim-settings = {
    utility.images.image-nvim = {
      enable = true;
      setupOpts = {
        backend = "kitty";
        processor = "magick_rock"; # or "magick_cli"
        integrations = {
          markdown = {
            only_render_image_at_cursor = true;
          };
        };
      };
    };
  };
}
