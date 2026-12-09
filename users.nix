# Users: the hades account and the login shell.
{ pkgs, ... }:

{
  users.users.hades = {
    isNormalUser = true;
    description = "hades";
    extraGroups = [ "networkmanager" "wheel" "video" "audio" "input" ];
    shell = pkgs.fish;
  };

  programs.fish.enable = true;
}
