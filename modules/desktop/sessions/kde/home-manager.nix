{ den, inputs, ... }:
{
  den.aspects = {
    desktop.sessions.kde = {
      includes = [
        den.aspects.desktop.default-apps
        den.aspects.programs.input-methods.xremap.kde
      ];

      homeManager = {
        imports = [
          inputs.plasma-manager.homeModules.plasma-manager
        ];
      };
    };
  };
}
