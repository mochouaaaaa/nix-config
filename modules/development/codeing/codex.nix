{ den, ... }:
{
  den.aspects = {
    development.codeing = {
      codex = {
        persistHome.directories = [ ".config/codex" ];

        hmLinux =
          { pkgs, ... }:
          {
            home.packages = [ pkgs.bubblewrap ];

            programs.codex = {
              enable = true;
              mutableSettings = true;
            };
          };

        hmDarwin = {
          programs.codex.enable = true;
        };

        includes = [
          (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.profiles.desktop.session) {
            homeManager = { pkgs, lib, ... }: {
              home.packages = lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.chatgpt;
            };
          })
        ];
      };
    };
  };
}
