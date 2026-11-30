{
  den.aspects."system.defaults".includes = [
    ({ user }: {
      darwin = {
        system.primaryUser = user.userName;

        system.defaults = {
          menuExtraClock.Show24Hour = true;
          NSGlobalDomain = {
            "com.apple.sound.beep.volume" = 0.0;
            "com.apple.sound.beep.feedback" = 0;
          };
        };
      };
    })
  ];
}
