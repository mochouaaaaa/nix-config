{
  den.aspects.home.git = {

    neovim-settings = {
      git = {
        enable = true;
        gitsigns = {
          mappings = { };
          setupOpts = {
            current_line_blame = true;
            current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d %H:%M> - <summary>";
          };
        };
      };
    };

    homeManager =
      {
        config,
        lib,
        mylib,
        pkgs,
        user,
        ...
      }:
      {
        home.activation.createGitAllowedSigners =
          lib.mkIf (user.identity.signingKey != null && user.identity.email != null)
            (
              mylib.hm.dag.entryAfter [ "linkGeneration" ] ''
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
              ''
            );

        programs = {
          gh.enable = true;
          git = {
            enable = true;
            lfs.enable = true;

            signing = lib.mkIf (user.identity.signingKey != null) {
              key =
                if lib.hasPrefix "/" user.identity.signingKey then
                  user.identity.signingKey
                else
                  "${config.home.homeDirectory}/${user.identity.signingKey}";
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
              user =
                lib.optionalAttrs (user.identity.gitName != null) {
                  name = user.identity.gitName;
                }
                // lib.optionalAttrs (user.identity.email != null) {
                  email = user.identity.email;
                };

              init.defaultBranch = "main";
              push.autoSetupRemote = true;
              pull.rebase = true;

              gpg.ssh.allowedSignersFile = "${config.xdg.configHome}/git/allowed-signers";

              url = lib.optionalAttrs (user.identity.github != null) {
                "ssh://git@github.com/${user.identity.github}/" = {
                  insteadOf = "https://github.com/${user.identity.github}/";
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

        };
      };
  };
}
