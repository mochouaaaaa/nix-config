{ lib, ... }:
{
  den.aspects.development.editors.neovim.neovim-settings.comments.comment-nvim = {
    enable = true;
    mappings = lib.genAttrs [
      "toggleCurrentBlock"
      "toggleCurrentLine"
      "toggleOpLeaderBlock"
      "toggleOpLeaderLine"
      "toggleSelectedBlock"
      "toggleSelectedLine"
    ] (_: "<D-/>");
  };
}
