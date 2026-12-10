{
  den.aspects.development.languages.rust = {
    persistHome.directories = [
      ".local/share/cargo"
      ".local/share/rustup"
    ];

    homeManager = { config, pkgs, ... }: {
      home.sessionVariables = {
        CARGO_HOME = "${config.xdg.dataHome}/cargo";
        RUSTUP_HOME = "${config.xdg.dataHome}/rustup";
      };

      home.packages = with pkgs; [
        rustup
        bacon
      ];
    };

    neovim-plugins = { pkgs, ... }: with pkgs.vimPlugins;
      [
        (nvim-treesitter.withPlugins (p: [
          p.rust
          p.ron
        ]))
      ];

  };
}
