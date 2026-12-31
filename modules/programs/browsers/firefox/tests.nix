{ inputs, lib, ... }: {
  den.aspects.programs.browsers.firefox = {
    tests =
      { homeConfig, system, ... }:
      lib.optionalAttrs (homeConfig.programs.vicinae.enable or false) {
        test-vicinaeFirefoxProfile = {
          expr =
            homeConfig.programs.vicinae.settings.providers."@knoopx/${
              inputs.vicinae-extensions.packages.${system}.firefox.name
            }".preferences.profile_dir;
          expected = homeConfig.programs.firefox.configPath;
        };
      };
  };
}
