{
  den.aspects.desktop.sessions.umbriel.homeManager =
    { config, osConfig, ... }:
    let
      cursor = osConfig.home-manager.users.${config.home.username}.home.pointerCursor;
    in
    {

      programs.umbriel.settings.input = {
        cursor = {
          inherit (cursor) size;
          theme = cursor.name;
        };
        keyboard = {
          numlock_toggle = true;
          repeat_rate = 50;
          repeat_delay = 200;
        };
        touchpad = {
          natural_scroll = true;
          disable_while_typing = true;
          scroll_factor = 1.15;
        };
      };
    };

}
