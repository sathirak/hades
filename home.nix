{ config, pkgs, ... }:

{
  home.username = "hades";
  home.homeDirectory = "/home/hades";
  home.stateVersion = "26.05";

  # NOTE: fish is enabled system-wide in configuration.nix. Home Manager's
  # programs.fish module is deliberately NOT used: it would generate
  # ~/.config/fish/config.fish and clobber the existing one (managed in the
  # dotfiles repo at ~/.config).

  # User-level GNOME settings.
  # The user dconf database takes precedence over the system-wide one, so the
  # MacTahoe GTK theme is set here as well to make sure it is actually applied.
  dconf = {
    enable = true;
    settings = {
      "org/gnome/desktop/interface" = {
        gtk-theme = "MacTahoe-Dark";
        color-scheme = "prefer-dark";
        icon-theme = "MacTahoe";
        cursor-theme = "MacTahoe";
      };
    };
  };
}
