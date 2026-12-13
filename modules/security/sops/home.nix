{ lib, ... }:
{
  den.aspects.security.sops = {
    homeManager =
      { config, ... }:
      let
        inherit (config.sops) secrets;
      in
      {
        sops = {
          defaultSopsFile = ./secrets.yaml;
          age = {
            keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
            generateKey = false;
          };

          secrets = {
            github_token.key = "home/github_token";
            fittencode = {
              key = "home/fittencode";
              path = "${config.xdg.dataHome}/nvim/fittencode/api_key.json";
            };
            codestral.key = "home/codestral";
            gemini.key = "home/gemini";
            caldav_icloud.key = "home/caldav_icloud";
          };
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

    hmLinux =
      {
        config,
        pkgs,
        ...
      }:
      let
        extensions = config.profiles.vicinae.extensions;
        githubToken = config.sops.placeholder.github_token;
      in
      {
        sops.templates."vicinae-secrets.json".content = builtins.toJSON {
          providers = {
            "@knoopx/${extensions.github.name}".preferences.personalAccessToken = githubToken;
            "@knoopx/${extensions.nix.name}".preferences.githubToken = githubToken;
          };
        };
        programs.vicinae.settings.imports = [ config.sops.templates."vicinae-secrets.json".path ];

        accounts.calendar.accounts.icloud.remote.passwordCommand = [
          "${pkgs.coreutils}/bin/cat"
          config.sops.secrets.caldav_icloud.path
        ];
      };
  };
}
