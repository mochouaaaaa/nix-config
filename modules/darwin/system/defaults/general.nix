{
  den.aspects.macos.system.darwin = { host, lib, ... }: {
    system.primaryUser = lib.mkIf (host.primaryUser != null) host.primaryUser;
    system.defaults = {
      menuExtraClock.Show24Hour = true;
      NSGlobalDomain = {
        "com.apple.sound.beep.volume" = 0.0;
        "com.apple.sound.beep.feedback" = 0;
      };
    };
  };
}
