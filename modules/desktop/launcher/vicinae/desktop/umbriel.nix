_: {
  den.aspects.desktop.launcher.vicinae.umbriel.homeManager = {
    programs.umbriel.settings.keybinds."Mod+Space" = "spawn vicinae toggle";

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
