{ den, ... }:
{
  den.aspects.profiles.darwin = {
    base.includes = with den.aspects; [
      profiles.base
      macos.environment
      macos.system
      security.local-auth
    ];

    desktop =
      {
        applications ? with den.aspects.profiles.desktop.apps; [
          darwin.inputs
          darwin.browsers
        ],
        ...
      }:
      {
        includes =
          with den.aspects;
          [
            profiles.darwin.base
            profiles.desktop.session
            macos.homebrew
            appearance.fonts
          ]
          ++ applications;
      };
  };
}
