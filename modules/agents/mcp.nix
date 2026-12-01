{ inputs, ... }: {
  den.aspects.agents.provides.mcp = {
    homeManager = {
      imports = [ inputs.mcp-servers-nix.homeManagerModules.default ];

      programs.mcp.enable = true;

      mcp-servers.programs = {
        git.enable = true;
        github.enable = true;
        context7.enable = true;

        codex.enable = true;
      };
    };
  };
}
