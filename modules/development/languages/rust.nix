{
  den.aspects.development.languages.rust = {
    persistHome.directories = [
      ".local/share/cargo"
      ".local/share/rustup"
    ];

    neovim-settings = {
      globals.lazyvim_rust_diagnostics = "rust-analyzer";
      languages.rust = {
        enable = true;
        format.enable = true;
      };
    };

    homeManager = { config, ... }: {
      home.sessionVariables = {
        CARGO_HOME = "${config.xdg.dataHome}/cargo";
        RUSTUP_HOME = "${config.xdg.dataHome}/rustup";
      };
    };

  };
}
