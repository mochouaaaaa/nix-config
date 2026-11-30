{
  den.aspects.media.provides.live.homeManager =
    {
      pkgs,
      ...
    }:
    {

      home.packages = with pkgs; [
        kooha

        hypnotix
        piliplus
      ];

      programs.obs-studio = {
        enable = true;
        package = pkgs.obs-studio;
        plugins = with pkgs.obs-studio-plugins; [
          wlrobs
          obs-vaapi
          obs-teleport
          obs-hyperion
          droidcam-obs
          obs-vkcapture
          obs-gstreamer
          obs-3d-effect
          obs-multi-rtmp
          obs-source-clone
          obs-shaderfilter
          obs-source-record
          obs-livesplit-one
          looking-glass-obs
          obs-vintage-filter
          obs-command-source
          obs-move-transition
          obs-backgroundremoval
          advanced-scene-switcher
          obs-pipewire-audio-capture
        ];
      };

    };

  den.aspects.preservation.includes = [
    (
      { user }:
      {
        nixos =
          {
            lib,
            pkgs,
            config,
            ...
          }:
          let
            userName = user.userName;
            homePackages = config.home-manager.users.${userName}.home.packages or [ ];
          in
          {
            profiles.preservation.users.${userName}.directories =
              lib.optionals config.home-manager.users.${userName}.programs.obs-studio.enable [
                ".config/obs-studio"
              ]
              ++ lib.optionals (lib.elem pkgs.piliplus homePackages) [
                ".local/share/com.example.piliplus"
              ];
          };
      }
    )
  ];
}
