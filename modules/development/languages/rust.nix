{
  den.aspects = {
    development.provides.rust = {

      persistHome.directories = [
        ".local/share/cargo"
        ".local/share/rustup"
      ];

      homeManager = { pkgs, config, ... }: {

        programs.neovim = {
          plugins = with pkgs.vimPlugins; [
            (nvim-treesitter.withPlugins (p: [
              p.rust
              p.ron
            ]))
          ];
          extraPackages = [ pkgs.bacon ];
        };

        home.packages = [ pkgs.rustup ];
        home.sessionVariables = {
          CARGO_HOME = "${config.xdg.dataHome}/cargo";
          RUSTUP_HOME = "${config.xdg.dataHome}/rustup";
        };
      };
    };
  };

}
