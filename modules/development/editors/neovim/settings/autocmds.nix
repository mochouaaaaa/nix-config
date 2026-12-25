{ lib, ... }:
{
  den.aspects.development.editors.neovim.neovim-settings = {
    augroups = [
      {
        name = "NvfFileType";
        clear = true;
      }
    ];

    autocmds = [
      {
        event = [ "FileType" ];
        group = "NvfFileType";
        desc = "Disable automatic comment continuation";
        command = "setlocal formatoptions-=c formatoptions-=r formatoptions-=o";
      }
      {
        event = [ "FileType" ];
        pattern = [
          "*commit*"
          "*rebase*"
        ];
        group = "NvfFileType";
        desc = "Skip LazyVim cursor restoration for commits and rebases";
        callback = lib.generators.mkLuaInline ''
          function(event)
            vim.b[event.buf].lazyvim_last_loc = true
          end
        '';
      }
    ];
  };
}
