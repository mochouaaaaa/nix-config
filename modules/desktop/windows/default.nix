{ lib, ... }:
let
  inherit (lib) types;
in
{
  # Applications contribute matches/actions; _rules.nix validates and merges
  # them. Only each session's window-rules.nix renders the native options.
  den.attributes.desktop-window-settings = {
    description = "Application window rules for Hyprland, Niri and Umbriel.";
    type = types.attrsOf types.anything;
  };
}
