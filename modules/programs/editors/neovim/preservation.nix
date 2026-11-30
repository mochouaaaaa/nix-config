{
  den.aspects.preservation.includes = [
    ({ user }: {
      nixos =
        {
          lib,
          config,
          ...
        }:
        {
          profiles.preservation.users.${user.userName}.directories =
            lib.optionals config.home-manager.users.${user.userName}.programs.neovim.enable
              [
                ".local/share/nvim"
                ".local/state/nvim"
                ".local/nvim/catppuccin"
              ];
        };
    })
  ];
}
