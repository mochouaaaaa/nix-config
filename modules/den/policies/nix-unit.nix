{
  flake-file.inputs.nix-unit = {
    url = "github:nix-community/nix-unit";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      treefmt-nix.follows = "treefmt-nix";
      nix-github-actions.follows = "";
    };
  };
}
