{ den, ... }:
{
  den.aspects = {
    desktop-kde = {
      includes = [
        den.aspects.desktop-default-apps
      ];

      homeManager = { inputs, ... }: {
        imports = [
          inputs.plasma-manager.homeModules.plasma-manager
        ];
      };
    };
  };
}
