{ den, lib, ... }:
{
  den.aspects.profiles.workstation = {
    # `applications`: explicit list of den.aspects.profiles.desktop.apps.* references.
    # `platformApps`: { nixos = [ ... ]; darwin = [ ... ]; } chosen by host class.
    # When both are omitted, each platform profile uses its own default.
    base =
      {
        displayManager ? null,
        applications ? null,
        platformApps ? null,
        ...
      }:
      {
        includes = [
          den.aspects.profiles.cli.system
          den.aspects.programs.terminals.kitty
          # Single platform dispatch point.
          (
            { host, ... }:
            let
              apps =
                if applications != null then
                  { inherit applications; }
                else if platformApps != null then
                  { applications = platformApps.${host.class} or [ ]; }
                else
                  { };
            in
            {
              includes =
                if host.class == "darwin" then
                  [ (den.aspects.profiles.darwin.desktop apps) ]
                else
                  assert lib.assertMsg (
                    host.desktop.session != null
                  ) "Host '${host.name}' uses a workstation profile but sets no host.desktop.session.";
                  [
                    (den.aspects.profiles.desktop.configured (
                      {
                        inherit (host.desktop) session;
                        inherit displayManager;
                      }
                      // apps
                    ))
                  ];
            }
          )
        ];
      };

    development =
      args@{
        languages ? [
          "nix"
          "go"
          "python"
          "rust"
          "node"
        ],
        ...
      }:
      {
        includes = [
          (den.aspects.profiles.workstation.base (removeAttrs args [ "languages" ]))
          (den.aspects.profiles.development { inherit languages; })
        ];
      };

    full = args: {
      includes = [
        (den.aspects.profiles.workstation.development (
          {
            platformApps = with den.aspects.profiles.desktop.apps; {
              nixos = [ full-linux ];
              darwin = [ full-darwin ];
            };
          }
          // args
        ))
      ];
    };
  };
}
