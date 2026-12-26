{
  den.aspects = {

    programs.cli.direnv = {

      persistHome.directories = [ ".local/share/direnv" ];

      hmLinux = {
        programs.direnv.enableGitIntegration = true;
      };

      neovim-settings = {
        utility.direnv.enable = true;
      };

      homeManager =
        {
          pkgs,
          config,
          ...
        }:
        {
          home.packages = with pkgs; [
            (writeShellApplication {
              name = "nixify";
              runtimeInputs = [
                coreutils
              ];
              text = ''
                if [ ! -e ./.envrc ]; then
                  echo "use nix" > .envrc
                  direnv allow
                fi
                if [[ ! -e shell.nix ]] && [[ ! -e default.nix ]]; then
                  cat > default.nix <<'EOF'
                with import <nixpkgs> {};
                mkShell {
                    nativeBuildInputs = [
                        bashInteractive
                    ];
                }
                EOF
                  ''${EDITOR:-nvim} default.nix
                fi
              '';
            })
            (writeShellApplication {
              name = "flakify";
              runtimeInputs = [ ];
              text = ''
                if [ ! -e flake.nix ]; then
                  nix flake new -t github:nix-community/nix-direnv .
                elif [ ! -e .envrc ]; then
                  echo "use flake" > .envrc
                  direnv allow
                fi
                ''${EDITOR:-nvim} flake.nix
              '';
            })
          ];

          programs.mise = {
            enable = false;
            enableBashIntegration = true;
            enableZshIntegration = true;
            globalConfig = {
              env = {
                MISE_NIX_ALLOW_LOCAL_FLAKES = "true";
              };
              settings = {
                all_compile = false;
              };
            };
          };

          programs.direnv = {
            enable = true;
            nix-direnv.enable = true;
            mise.enable = config.programs.mise.enable;
            enableZshIntegration = config.programs.zsh.enable;
            enableBashIntegration = config.programs.bash.enable;
            enableFishIntegration = config.programs.fish.enable;
          };
        };
    };

  };
}
