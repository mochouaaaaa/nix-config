{
  den.aspects.development.editors.emacs = {
    noctalia-templates = {
      homeManager = _: {
        programs.emacs.extraConfig = ''
          (add-to-list 'custom-theme-load-path "~/.emacs.d/themes/")
          (load-theme 'noctalia t)
        '';
      };
    };

    homeManager = { pkgs, config, ... }: {

      programs.emacs = {
        enable = true;
        # Select a platform-appropriate build in the importing system if needed.
        package = pkgs.emacs;
        extraPackages =
          epkgs: with epkgs; [
            catppuccin-theme
            doom-modeline
            which-key
            nerd-icons
            nerd-icons-completion
            evil
            evil-collection
            general
            vertico
            orderless
            marginalia
            consult
            embark
            corfu
            cape
            yasnippet
            yasnippet-snippets
            dirvish
            magit
            diff-hl
            vterm
            markdown-mode
          ];
      };

      xdg.configFile = config.profiles.dotfileLink "emacs";

    };
  };
}
