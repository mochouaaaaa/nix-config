{ den, inputs, ... }:
let
  withAgenix = aspect: { hasAspect, ... }: hasAspect den.aspects.security.agenix && hasAspect aspect;
in
{
  den.schema.user.imports = [ { roles = [ den.aspects.profiles.personal.credentials ]; } ];

  den.aspects.profiles.personal.credentials.includes = [
    (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.security.agenix) {
      homeManager =
        { config, lib, ... }:
        {
          age.secrets.github_token.rekeyFile = "${inputs.mysecrets}/home/github_token.age";
          programs.zsh.envExtra = lib.mkBefore ''
            export GITHUB_TOKEN="$(<"${config.age.secrets.github_token.path}")"
            if [[ -n "$GITHUB_TOKEN" ]]; then
              export NIX_CONFIG="$(printf '%s\nextra-access-tokens = github.com=%s' "''${NIX_CONFIG:-}" "$GITHUB_TOKEN")"
            fi
          '';
        };
    })
    (den.lib.policy.when (withAgenix den.aspects.development.editors.neovim) {
      homeManager =
        { config, lib, ... }:
        {
          age.secrets = {
            fittencode = {
              rekeyFile = "${inputs.mysecrets}/home/fittencode.age";
              path = "${config.xdg.dataHome}/nvim/fittencode/api_key.json";
            };
            codestral.rekeyFile = "${inputs.mysecrets}/home/codestral.age";
            gemini.rekeyFile = "${inputs.mysecrets}/home/gemini.age";
          };
          programs.zsh.envExtra = lib.mkBefore ''
            export CODESTRAL_API_KEY="$(<"${config.age.secrets.codestral.path}")"
            export GEMINI_API_KEY="$(<"${config.age.secrets.gemini.path}")"
          '';
        };
    })
    (den.lib.policy.when (withAgenix den.aspects.desktop.launcher.vicinae) {
      homeManager =
        { config, ... }:
        {
          age.secrets.vicinae_github = {
            rekeyFile = "${inputs.mysecrets}/home/vicinae_github.age";
            path = "${config.xdg.configHome}/vicinae/github";
          };
          programs.vicinae.settings.imports = [ config.age.secrets.vicinae_github.path ];
        };
    })
  ];
}
