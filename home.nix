{ config, pkgs, ... }:

{
  home.username = "hades";
  home.homeDirectory = "/home/hades";
  home.stateVersion = "26.05";

  # NOTE: fish is enabled system-wide in configuration.nix. Home Manager's
  # programs.fish module is deliberately NOT used: it would generate
  # ~/.config/fish/config.fish and clobber the existing one (managed in the
  # dotfiles repo at ~/.config).
}
