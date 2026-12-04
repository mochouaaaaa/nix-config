{ den, ... }:
{
  den.aspects.launcher.provides.vicinae.umbriel.homeManager =
    {
      host,
      lib,
      ...
    }:
    lib.optionalAttrs (host.hasAspect den.aspects.profiles.desktop.sessions.umbriel) {
      programs.umbriel.settings.layer_rule = [
        {
          match.namespace = "vicinae";
          blur = true;
          blur_ignore_alpha = 0.6;
          blur_optimized = false;
        }
      ];
    };
}
