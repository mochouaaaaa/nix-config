_: {
  den.aspects.desktop.user = {
    homeManager =
      { pkgs, myvars, ... }:
      let
        face = pkgs.fetchurl {
          url = "https://github.com/${myvars.githubUsername}.png";
          hash = "sha256-xNnccpACVHCXLHs7rWYLdyAKGSbRcG2/u1U4PDECKbw=";
        };
      in
      {
        home.file.".face".source = face;
      };
  };
}
