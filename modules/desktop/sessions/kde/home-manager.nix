{ den, ... }:
{
  den.aspects = {
    desktop.sessions.kde = {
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
