{
  den.aspects.development.editors.neovide.homeManager =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    let
      fontFamily = config.profiles.fonts.default or "Monaco Nerd Font";
    in
    {
      programs.neovide = {
        enable = false;
        settings = {
          fork = true;
          frame = "none";
          idle = true;
          maximized = false;
          neovim-bin = "${config.programs.nvf.finalPackage}/bin/nvim";
          no-multigrid = false;
          srgb = true;
          tabs = true;
          theme = "auto";
          mouse-cursor-icon = "arrow";
          title-hidden = true;
          vsync = true;
          wsl = false;
          font = {
            normal = [ fontFamily ]; # Will use the bundled Fira Code Nerd Font by default
            size = 17;
          };
          box-drawing = {
            mode = "native";
          };
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
          wayland-app-id = "org.neovim.Neovide";
        };
      };
    };

}
