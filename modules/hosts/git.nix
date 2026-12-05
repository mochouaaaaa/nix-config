{
  den.aspects.host.git = {
    provides.to-users.homeManager =
      {
        config,
        lib,
        mylib,
        pkgs,
        myvars,
        ...
      }:
      {
        home.activation.createGitAllowedSigners = mylib.hm.dag.entryAfter [ "linkGeneration" ] ''
          (
            signing_key=${lib.escapeShellArg config.programs.git.signing.key}
            allowed_signers=${lib.escapeShellArg config.programs.git.settings.gpg.ssh.allowedSignersFile}
            principal=${lib.escapeShellArg config.programs.git.settings.user.email}

            if [[ -f "$signing_key" && ! -e "$allowed_signers" && ! -L "$allowed_signers" ]]; then
              read -r key_type key_data _ < "$signing_key" || true
              if [[ -n "$key_data" ]] && ${lib.getExe' pkgs.openssh "ssh-keygen"} -lf "$signing_key" >/dev/null; then
                run mkdir -p -- "$(dirname -- "$allowed_signers")"
                run ${lib.getExe pkgs.bash} -eu -c '
                  temporary_signers=$(mktemp "$1.XXXXXX")
                  cleanup() { rm -f -- "$temporary_signers"; }
                  trap cleanup EXIT
                  printf "%s namespaces=\"git\" %s %s\n" "$2" "$3" "$4" > "$temporary_signers"
                  ${lib.getExe' pkgs.coreutils "mv"} -T --update=none -- "$temporary_signers" "$1"
                ' bash "$allowed_signers" "$principal" "$key_type" "$key_data"
              fi
            fi
          )
        '';

        programs = {
          gh.enable = true;
          git = {
            enable = true;
            lfs.enable = true;

            signing = {
              key = "${config.home.homeDirectory}/.ssh/github.pub";
              signByDefault = true;
              format = "ssh";
            };

            ignores = [
              # macOS
              ".AppleDouble"
              ".LSOverride"
              "._*"
              ".DS_Store"
              ".Spotlight-V100"
              ".Trashes"
              ".fseventsd"
              ".TemporaryItems"
              ".VolumeIcon.icns"
              ".com.apple.timemachine.donotpresent"
              ".AppleDB"
              ".AppleDesktop"
              "Network Trash Folder"
              "Temporary Items"
              ".apdisk"
              ".Trash-1000"
              ".DocumentRevisions-V100"

              # Windows
              "Desktop.ini"
              "Thumbs.db"

              # Python
              "__pycache__/"
              "*.pyc"

              # C++
              "*.out"

              # Applications
              "venv/"
              "node_modules/"
              ".sass-cache"

              # Temporary files
              "*.swp"
              "*.swa"
              "*.swo"
              "*.orig"

              # Editors
              ".vscode/"
              ".idea"

              # direnv
              ".direnv/"
            ];

            settings = {
              user = {
                name = myvars.githubUsername;
                email = myvars.useremail;
              };

              init.defaultBranch = "main";
              push.autoSetupRemote = true;
              pull.rebase = true;

              gpg.ssh.allowedSignersFile = "${config.xdg.configHome}/git/allowed-signers";

              url = {
                "ssh://git@github.com/${myvars.githubUsername}/" = {
                  insteadOf = "https://github.com/${myvars.githubUsername}/";
                };
              };
            };
          };

          delta = {
            enable = true;
            enableGitIntegration = true;
            options = {
              side-by-side = true;
              line-numbers = true;
              true-color = "always";
            };
          };

          neovim.plugins = with pkgs.vimPlugins; [
            (nvim-treesitter.withPlugins (p: [
              p.git_config
              p.gitcommit
              p.git_rebase
              p.gitignore
              p.gitattributes
            ]))
          ];

        };
      };
  };
}
