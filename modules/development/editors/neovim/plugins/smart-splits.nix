{
  den.aspects.development.editors.neovim = {
    neovim-plugins = { pkgs, ... }: {
      "smart-splits.nvim" = pkgs.fetchFromGitHub {
        owner = "smart-splits-nvim";
        repo = "smart-splits.nvim";
        rev = "3dac2b045fa6c7decd9ce0403df58eeb99397be0";
        hash = "sha256-3Dh7pW1AKqOXDzWDxhLuv0MrLjvBT59SZ0PGsGFPUSA=";
      };
      backend-kitty = pkgs.fetchFromGitHub {
        owner = "smart-splits-nvim";
        repo = "backend-kitty";
        rev = "2190fa9e268dfce2bc194859b4d4890adf1e7ae3";
        hash = "sha256-ZfYXwQTLDFMm+O/c7jhFI/3FCWeKgsTkQmuqmj/y0JU=";
      };
    };
  };
}
