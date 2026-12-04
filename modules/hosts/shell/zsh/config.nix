{ den, ... }:
let
  historyPath = ".local/share/zsh/history";
in
{
  den.aspects.shell.zsh = {
    includes = [
      (den.batteries.user-shell "zsh")
    ];

    persistHome.directories = [ historyPath ];

    provides.to-users.homeManager =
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
            enableCompletion = true;
            dotDir = "${config.xdg.configHome}/zsh";
            history = {
              path = "$HOME/${historyPath}";
              size = 10000;
              save = 10000;
              append = true;
              saveNoDups = true;
              ignoreSpace = true;
              ignoreAllDups = true;
              findNoDups = true;
              extended = true;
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
