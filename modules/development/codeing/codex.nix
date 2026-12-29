{ den, ... }: {
  den.aspects = {
    development.codeing = {
      codex = {
        noctalia-templates = {
          community_ids = [ "codex" ];
        };
        persistHome.directories = [ ".config/codex" ];

        homeManager = {
          programs.codex = {
            context = ''
              ## Communication & User-facing message

              - The goal of communication is make the knowledge easily comprehendible. You
                MUST optimize the messages for visual thinking person, like "show, don't
                tell". Use more methods beyond "show, don't tell".
              - For example, show pseudocode code snippets, make visual comparisons that can
                be seen, build interactive prototypes, or make graphs. MUST NOT re-explain the
                shown subject. Or even better, after showing the subject, don't say
                unnecessary thing.
              - Avoid repetitiveness. Don't dump a wall of texts to the user. Say the thing
                that contributes to new knowledge and stop. MUST separate your
                thought/operation monologue from user-facing message. Keep details that only
                matter to you away from user-facing message.
              - Outdated? Don't repeat it. Domain knowledge? Don't repeat it. User already
                knows? Don't repeat it. It can be inferred from context? Don't repeat it. MUST
                NOT explain things like _subject/fact_, not _negative subject/fact_, or
                _subject_ — *supplement to the subject". Say the subject and STOP.
              - MUST assume the user has high expertise in the task and the domain. They don't
                need your teaching on the building blocks. Don't repeat common knowledge of
                the domain. For example, don't advise "link abc with cc -labc", don't repeat
                "packages from nixpkgs are substituted from cache.nixos.org", or "main returns
                anyhow::Result so that..."
              - When writing user-facing messages, MUST use straight, plain and simple
                language in terms of wording, phrasing, and expression. Avoid any jargon or
                rarely used words.

              ## Writing comments

              - Code comments are not a changelog. MUST NOT write comments as they are records
                of what you have done. On the other hand, you MUST write comments to document
                the critical invariants.

              ## Look Things Up

              - MUST NOT hallucinate options, APIs, flags. Look it up using web search, local
              - cached source code, or Context7. Rust specific: Use $CARGO_HOME instead of
                ~/.cargo.

              ## Efficiently access remote resources

              - You SHOULD fetch and store remote resources, then work locally. Prefer
                efficient access methods like public API if available. Avoid hammering remote
                service.
              - For example, when working with code forges like GitHub and Codeberg,
                downloading the tarball is more efficient than git clone than curl individual
                files.
              - You SHOULD cache the resources to /tmp/<topic>/ to avoid wasting disk space.
            '';
            enableMcpIntegration = true;
          };
          mcp-servers.programs.codex.enable = true;
        };

        hmLinux =
          { pkgs, ... }:
          {
            home.packages = [ pkgs.bubblewrap ];

            programs.codex = {
              enable = true;
              mutableSettings = true;
            };
          };

        hmDarwin = {
          programs.codex.enable = true;
        };

        includes = [
          (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.profiles.desktop.session) {
            homeManager = { pkgs, lib, ... }: {
              home.packages = lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.chatgpt;
            };
          })
        ];
      };
    };
  };
}
