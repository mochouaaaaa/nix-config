{
  den.aspects.development.editors.neovim = {
    neovim-plugins = { pkgs, ... }: {
      "markdown-preview.nvim" = pkgs.vimPlugins.markdown-preview-nvim;
    };
    neovim-settings.filetype = {
      filename = {
        ".clangd" = "yaml";
        "run.test" = "python";
        "ansible.yaml" = "yaml.ansible";
        "gitlab.txt" = "markdown";
        "github.txt" = "markdown";
      };

      extension = {
        ezi = "ezi";
        launch = "python";
        cu = "cpp";
        cuh = "cpp";
        ansible = "yaml.ansible";
        gitignore = "gitignore";
        gitconfig = "gitconfig";
        rviz = "yaml";
      };

      pattern = {
        "gitlab.*%.txt" = "markdown";
        "github.*%.txt" = "markdown";
        ".*%.ansible%.ya?ml" = "yaml.ansible";
        ".*/docker%-compose.*%.ya?ml" = "yaml.docker-compose";
        ".*/%.gitlab%-ci%.ya?ml" = "yaml.gitlab";
        ".*/values%.ya?ml" = "yaml.helm-values";
      };
    };
  };
}
