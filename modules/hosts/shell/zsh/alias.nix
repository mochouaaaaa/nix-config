{
  den.aspects.shell.zsh = {
    homeManager =
      {
        lib,
        pkgs,
        config,
        ...
      }:
      {
        xdg.userDirs.projects = lib.mkDefault "${config.home.homeDirectory}/Projects";
        home = {
          packages = [
            (pkgs.writeShellApplication {
              name = "bak";
              runtimeInputs = [ pkgs.coreutils ];

              text = ''
                if [[ $# -eq 0 ]]; then
                  echo "Usage: bak <file-or-directory...> [--suffix SUFFIX]" >&2
                  exit 1
                fi

                suffix="$(date +%Y%m%d-%H%M%S)"
                files=()

                while [[ $# -gt 0 ]]; do
                  if [[ "$1" == "--suffix" ]]; then
                    if [[ $# -lt 2 ]]; then
                      echo "Error: --suffix requires a value" >&2
                      exit 1
                    fi
                    suffix="$2"
                    shift 2
                  else
                    files+=("$1")
                    shift
                  fi
                done

                if [[ ''${#files[@]} -eq 0 ]]; then
                  echo "Error: no files or directories specified" >&2
                  exit 1
                fi

                for file in "''${files[@]}"; do
                  backup="''${file%/}.$suffix"
                  cp -HRivT -- "$file" "$backup"
                done
              '';
            })
          ];

          shellAliases = {
            du = lib.getExe pkgs.dust;
            ".." = "cd ..";
          };
        };

        programs.zsh = {
          dirHashes = {
            desktop = "${config.xdg.userDirs.desktop}";
            downloads = "${config.xdg.userDirs.download}";
            documents = "${config.xdg.userDirs.documents}";
            videos = "${config.xdg.userDirs.videos}";
            music = "${config.xdg.userDirs.music}";
            pictures = "${config.xdg.userDirs.pictures}";
            projects = "${config.xdg.userDirs.projects}";
          };
        };

      };

    hmDarwin = {
      programs.zsh.dirHashes.movies = "$HOME/Movies";
    };

  };
}
