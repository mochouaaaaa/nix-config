{ den, lib, ... }:
{
  den.aspects = {

    core = {
      includes = [
        den.aspects.shell._.zsh
        den.aspects.shell._.zsh-generic
      ];
    };

    shell.provides.zsh-generic =
      { user, class, ... }:
      lib.optionalAttrs (class == "nixos" || class == "darwin") {

        ${class} = { pkgs, ... }: {
          users.users.${user.userName}.description = "${user.userName}. up up up!";
          programs.zsh = {
            enable = true;
            enableCompletion = false;
            enableBashCompletion = false;
          };
          environment.shells = [ pkgs.zsh ];
        };

      };

    shell.provides.zsh.homeManager =
      {
        pkgs,
        config,
        ...
      }:
      {

        programs = {
          bash = {
            enable = true;
            package = pkgs.bashInteractive.override {
              inherit (pkgs) readline;
            };
          };
          zsh = {
            enable = true;
            # completionInit = ''
            #   autoload -U compinit && compinit -d /tmp/zcompdump-$(whoami)-$ZSH_VERSION
            # '';
            enableCompletion = true;
            dotDir = "${config.xdg.configHome}/zsh";
            history = {
              path = "$HOME/.local/share/zsh/history";
              size = 10000;
              save = 10000;
              append = true;
              saveNoDups = true;
              ignoreSpace = true;
              ignoreAllDups = true;
              findNoDups = true;
              extended = true; # timestamp
              expireDuplicatesFirst = true;
              ignorePatterns = [
                "rm *"
                "rm -rf *"
                "rm -rf /.*"
                "pkill *"
              ];
            };
          };
        };
      };
  };
}
