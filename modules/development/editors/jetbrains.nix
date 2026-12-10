{ den, ... }:
{
  den.aspects.development.editors.jetbrains = {
    persistHome.directories = [
      ".config/JetBrains"
      ".cache/JetBrains"
      ".local/share/JetBrains"
      ".config/.jetbra-free"
    ];

    includes = [
      (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.profiles.desktop.session) {
        darwinApplications =
          { lib, jetbrains-casks, ... }:
          {
            homebrew.casks = lib.unique (lib.flatten jetbrains-casks);
          };

        homeManager =
          {
            lib,
            pkgs,
            jetbrains-pkgs,
            ...
          }:
          lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
            home.packages = jetbrains-pkgs;
          };
      })
    ];
  };
}
