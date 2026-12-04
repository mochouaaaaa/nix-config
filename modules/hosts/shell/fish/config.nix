{ den, ... }:
let
  historyPath = ".local/share/fish";
in
{
  den.aspects.shell.fish = {
    includes = [
      (den.batteries.user-shell "fish")
    ];

    persistHome.directories = [ historyPath ];

    provides.to-users.homeManager =
      {
        lib,
        pkgs,
        ...
      }:
      {
        programs.fish = {
          enable = true;
          generateCompletions = true;
          interactiveShellInit = "set -g fish_greeting";
          shellAliases = {
            du = lib.getExe pkgs.dust;
            ".." = "cd ..";
          };
          functions.proxy = {
            description = "Enable or disable the local HTTP and SOCKS proxies";
            body = ''
              switch "$argv[1]"
                case on
                  set -gx http_proxy http://127.0.0.1:7890
                  set -gx https_proxy http://127.0.0.1:7890
                  set -gx all_proxy socks5://127.0.0.1:7891
                  printf '\e[91mProxy is enabled\e[0m\n'
                case off
                  set -e http_proxy https_proxy all_proxy
                  printf '\e[93mProxy is disabled\e[0m\n'
                case '*'
                  echo "Usage: proxy on|off"
              end
            '';
          };
        };
      };
  };
}
