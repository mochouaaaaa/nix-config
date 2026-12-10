_: {
  den.aspects.desktop.launcher.vicinae.umbriel.homeManager = _: {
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
