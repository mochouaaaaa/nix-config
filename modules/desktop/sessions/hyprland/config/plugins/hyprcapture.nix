{ inputs, ... }:
{
  flake-file.inputs.hyprcapture = {
    url = "github:gfhdhytghd/HyprCapture";
    inputs.hyprland.follows = "hyprland";
  };

  den.aspects.desktop.sessions.hyprland.homeManager =
    {
      lib,
      pkgs,
      ...
    }:
    let
      hyprcaptureOverlay =
        final: prev:
        let
          inherit (prev.stdenv.hostPlatform) system;
          upstream = inputs.hyprcapture.packages.${system}.hyprcapture;
          runtimeBinPath = lib.makeBinPath [
            # final.gpu-screen-recorder
            final.libnotify
            final.wl-clipboard-rs
          ];
        in
        {
          hyprcapture = upstream.overrideAttrs (old: {
            # The plugin and helper resolve binaries through this compiled-in list.
            cmakeFlags = map (
              flag:
              if lib.hasPrefix "-DHYPRCAPTURE_TRUSTED_BIN_DIRS=" flag then "${flag}:${runtimeBinPath}" else flag
            ) old.cmakeFlags;
          });
        };
      inherit (pkgs.extend hyprcaptureOverlay) hyprcapture;
    in
    {
      wayland.windowManager.hyprland = {
        plugins = [ hyprcapture ];
      };
    };
}
