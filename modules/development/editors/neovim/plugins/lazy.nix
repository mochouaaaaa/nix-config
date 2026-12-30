{
  den.aspects.development.editors.neovim.homeManager =
    {
      config,
      lib,
      pkgs,
      neovim-plugins,
      ...
    }:
    let
      inherit (config.programs.nvf.settings) vim mnw;
      inherit (mnw.plugins) startAttrs optAttrs;
      # Both extraPlugins and lazy.plugins are resolved by mnw. Keep loaders and
      # Treesitter data out of lazy.nvim's repository lookup.
      isPlugin =
        name: package:
        package != null
        && !(package.isTreesitterGrammar or false)
        && !(package.isTreesitterQuery or false)
        && vim.lazy.plugins.${name}.enabled or null != false
        && !(builtins.elem name [
          "lazy-nvim"
          "lz-n"
          "lzn-auto-require"
        ]);
      packages = lib.filterAttrs isPlugin optAttrs // lib.filterAttrs isPlugin startAttrs;
      # Match the full repository, not just a common basename such as "nvim".
      byRepo =
        name: package:
        let
          src = package.repository or package.src or { };
          repo = if src ? owner && src ? repo then "${src.owner}/${src.repo}" else name;
        in
        lib.nameValuePair repo package;
      plugins = lib.mapAttrs' byRepo packages // lib.mergeAttrsList neovim-plugins;
      dirs = lib.mapAttrs (_: toString) plugins;
      patterns = map (name: "/${name}.git") (builtins.attrNames plugins);
      toLua = lib.generators.toLua { };
    in
    {
      programs.nvf.settings.vim.extraPlugins = {
        LazyVim.package = pkgs.vimPlugins.LazyVim;
        lazy-nvim = {
          package = pkgs.vimPlugins.lazy-nvim;
          setup = ''
            do
              local dirs = ${toLua dirs}
              -- Set defaults before the user's single lazy.setup() call.
              local defaults = require("lazy.core.config").defaults
              defaults.lockfile = vim.g.nvim_config_dir .. "/lazy-lock.json"
              defaults.dev = {
                patterns = ${toLua patterns},
                fallback = false,
                path = function(plugin)
                  local url = plugin.url or ""
                  local repo = url:match("/([^/]+/[^/]+)%.git$")
                  local dir = dirs[plugin.name] or dirs[repo] or dirs[url:match("/([^/]+)%.git$")]
                  assert(dir, "Missing Nix plugin mapping: " .. plugin.name)
                  assert(vim.fn.isdirectory(dir) == 1, "Missing Nix plugin directory: " .. dir)
                  return dir
                end,
              }
              require("config.lazy")
            end
          '';
        };
      };
    };
}
