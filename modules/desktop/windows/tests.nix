{ den, lib, ... }: {
  den.aspects.desktop.sessions = lib.genAttrs [ "hyprland" "niri" "umbriel" ] (_: {
    tests =
      let
        inherit (den.lib.test) rejects evalAttribute;
      in
      {
        test-conflictingWindowRules = {
          expr = rejects (
            (import ./_rules.nix {
              inherit lib;
              session = "umbriel";
            })
              [
                {
                  id = "app";
                  floating = true;
                }
                {
                  id = "app";
                  floating = false;
                }
              ]
          );
          expected = true;
        };
        test-windowRulesStayInSession = {
          expr =
            let
              rulesFor =
                session:
                (import ./_rules.nix { inherit lib session; }) [
                  {
                    id = "app";
                    niri.workspace = 2;
                  }
                  { niri.window-rule = { }; }
                ];
            in
            (rulesFor "umbriel") == {
              rules = [ ];
              native = [ ];
            }
            &&
              (rulesFor "niri") == {
                rules = [
                  {
                    match.app-id = "^app$";
                    workspace = 2;
                  }
                ];
                native = [ { window-rule = { }; } ];
              };
          expected = true;
        };
        test-rejects-desktop-window-settings = {
          expr = rejects (evalAttribute "desktop-window-settings" [ ]);
          expected = true;
        };
      };
  });

}
