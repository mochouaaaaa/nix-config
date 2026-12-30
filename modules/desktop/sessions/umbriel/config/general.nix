{ inputs, ... }:
{
  den.aspects.desktop.sessions.umbriel.homeManager =
    { pkgs, ... }:
    let
      umbriel = inputs.umbriel.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    {
      programs.umbriel.settings = {
        include.optional.files = [
          "${umbriel}/share/umbriel/effects/border/pulse/effect.toml"
        ];
        general = {
          mod_key = "Super";
          show_cheatsheet = false;
        };
        workspaces.back_and_forth = true;
        layout = {
          gap = 4;
        };
        environment = {
          ELECTRON_OZONE_PLATFORM_HINT = "auto";
          SDL_VIDEODRIVER = "wayland";
        };
      };
    };
}
