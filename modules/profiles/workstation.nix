{ den, ... }: {
  # Platform-neutral workstation role. Platform-specific integration remains
  # in homeManager.linux and homeManager.darwin.
  den.aspects = {
    workstation = {
      includes = with den.aspects; [
        cli
        desktop-vscode
        desktop-kitty

        (developments-languages {
          languages = [
            "python"
            "go"
            "rust"
            "node"
          ];
        })

      ];

      # Keep the aggregate available as a Home Manager module.
      homeManager = _: { };
    };
  };
}
