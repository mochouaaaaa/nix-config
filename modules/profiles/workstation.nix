{ den, lib, ... }:
{
  den.aspects.profiles.workstation = {
    # `applications`: list of den.aspects.profiles.desktop.apps.* references.
    # When omitted, each platform profile uses its own default.
    base =
      {
        displayManager ? null,
        applications ? null,
        ...
      }:
      let
        apps = lib.optionalAttrs (applications != null) { inherit applications; };
      in
      {
        includes = [
          den.aspects.profiles.cli.system
          den.aspects.programs.terminals.kitty
          ({ host, ... }: {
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
          })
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
        ({ host, ... }: {
          includes = [
            (den.aspects.profiles.workstation.development (
              {
                applications =
                  with den.aspects.profiles.desktop.apps;
                  if host.class == "darwin" then
                    [
                      darwin.inputs
                      darwin.browsers
                      darwin.media
                      remote
                      networking
                      utilities
                    ]
                  else
                    [
                      inputs
                      browsers
                      communication
                      office
                      notes
                      media
                      audio
                      gaming
                      remote
                      email
                      api-clients
                      security
                      database
                      flatpak
                    ];
              }
              // args
            ))
          ];
        })
      ];
    };
  };
}
