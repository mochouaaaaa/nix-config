{ lib, inputs, ... }: {

  den.aspects.services.proxy.dae-mihomo = {
    tests =
      { homeConfig, system, ... }:
      lib.optionalAttrs (homeConfig.programs.vicinae.enable or false) {
        test-vicinaeQuirkInstallsClash = {
          expr = builtins.elem (toString inputs.vicinae-extensions.packages.${system}.vicinae-clash) (
            map toString homeConfig.programs.vicinae.extensions
          );
          expected = true;
        };
      };
  };

}
