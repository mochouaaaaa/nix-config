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

    sopsHome.module =
      { config, lib, ... }:
      let
        inherit (config.sops) secrets;
      in
      {
        sops.secrets = {
          github_token.key = "home/github_token";
          codestral.key = "home/codestral";
          gemini.key = "home/gemini";
        };

        programs.zsh.envExtra = lib.mkBefore ''
          export GITHUB_TOKEN="$(<"${secrets.github_token.path}")"
          if [[ -n "$GITHUB_TOKEN" ]]; then
            export NIX_CONFIG="$(printf '%s\nextra-access-tokens = github.com=%s' "''${NIX_CONFIG:-}" "$GITHUB_TOKEN")"
          fi
          export CODESTRAL_API_KEY="$(<"${secrets.codestral.path}")"
          export GEMINI_API_KEY="$(<"${secrets.gemini.path}")"
        '';
      };

    homeManager =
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
