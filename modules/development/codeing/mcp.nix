{ inputs, ... }: {
  den.aspects.development.codeing.mcp = {

    persistHome.directories = [ ".cc-switch" ];

    hmDarwin = { lib, ... }: {
      mcp-servers.programs = {
        serena.enable = lib.mkForce false;
        git.enable = lib.mkForce false;
      };
    };

    homeManager = { pkgs, lib, ... }: {
      imports = [ inputs.mcp-servers-nix.homeManagerModules.default ];

      home.packages = lib.optional (pkgs ? cc-switch) pkgs.cc-switch;

      programs = {
        mcp.enable = true;
        codex.enableMcpIntegration = true;
        opencode.enableMcpIntegration = true;
        zed-editor.enableMcpIntegration = true;
        claude-code.enableMcpIntegration = true;
        vscode.profiles.default = {
          userMcp = { };
          enableMcpIntegration = true;
        };
      };

      mcp-servers.programs = {
        git.enable = true;
        github.enable = true;
        serena.enable = true;
        context7.enable = true;

        codex.enable = true;
      };

    };
  };
}
