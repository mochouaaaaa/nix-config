{ inputs, ... }:
{
  den.aspects.desktop.sessions.cosmic.homeManager = {

    imports = [ inputs.cosmic-manager.homeManagerModules.cosmic-manager ];

    wayland.desktopManager.cosmic.enable = true;
    programs = {
      cosmic-edit = {
        enable = false;
      };
    };

  };
}
