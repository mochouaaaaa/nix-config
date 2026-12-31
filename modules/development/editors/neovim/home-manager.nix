{ inputs, ... }:
{
  flake-file.inputs.nvf = {
    url = "github:notashelf/nvf";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects = {
    development.editors.neovim = {
      persistHome.directories = [
        ".local/share/nvim"
        ".local/state/nvim"
        ".local/nvim/catppuccin"
      ];

      sopsHome.module = { config, ... }: {
        sops.secrets.fittencode = {
          key = "home/fittencode";
          path = "${config.xdg.dataHome}/nvim/fittencode/api_key.json";
        };
      };

      homeManager =
        {
          lib,
          pkgs,
          config,
          neovim-settings,
          ...
        }:
        let
          inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;
          nvimConfig = "${config.profiles.dotfiles}/nvim";
        in
        {
          imports = [ inputs.nvf.homeModules.default ];

          programs.nvf = {
            enable = true;
            defaultEditor = true;
            settings = {
              vim = lib.mkMerge (
                [
                  {
                    viAlias = false;
                    vimAlias = true;
                    appname = "nvim";
                    package = pkgs.neovim-unwrapped;
                    additionalRuntimePaths = [
                      {
                        path = nvimConfig;
                        position = "prepend";
                      }
                    ];
                    globals = {
                      IS_NIX = true;
                      nvim_config_dir = nvimConfig;
                      lazyvim_json = "${nvimConfig}/lazyvim.json";
                      is_linux = isLinux;
                      is_darwin = isDarwin;
                    };
                    clipboard = {
                      enable = true;
                      registers = "unnamedplus";
                      providers.wl-copy.enable = isLinux;
                    };
                    withRuby = false;
                    extraPackages = with pkgs; [
                      viu
                      ast-grep
                      fd
                      chafa
                      ffmpeg
                      ripgrep
                      sqlite
                      libgit2
                      mermaid-cli
                      diff-so-fancy
                      ghostscript
                      multimarkdown
                      icu
                      python313Packages.pylatexenc
                      lua51Packages.lua
                      lua51Packages.luarocks
                      prettier
                    ];
                  }
                ]
                ++ neovim-settings
              );

              mnw = {
                wrapperArgs = with pkgs; [
                  "--prefix"
                  "LD_LIBRARY_PATH"
                  ":"
                  (lib.makeLibraryPath [
                    stdenv.cc.cc
                    zlib
                    sqlite
                    openssl
                  ])
                ];
                extraLuaPackages = ps: [
                  ps.luarocks
                  ps.luacheck
                  ps.jsregexp
                  ps.nvim-web-devicons
                ];
              };
            };
          };
        };
    };
  };
}
