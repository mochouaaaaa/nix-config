{ inputs, ... }: {

  flake-file.inputs.mcp-servers-nix.url = "github:natsukium/mcp-servers-nix";

  den.aspects.development.codeing.mcp = {
    desktop-window-settings = {
      id = "cc-switch";
      floating = true;
    };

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
      };

    };
  };
}
