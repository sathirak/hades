# Games and game dependencies.
#
# This is the only place for gaming-related packages. The 32-bit graphics
# stack they need (hardware.graphics.enable32Bit) is in compute.nix.
{ pkgs, ... }:

{
  # Steam
  programs.steam.enable = true;

  environment.systemPackages = with pkgs; [
    # Windows game launcher / prefix manager
    lutris

    # Wine (64- and 32-bit) + the usual prefix helper
    wineWow64Packages.stable
    winetricks

    # Vulkan diagnostics (the driver itself comes from compute.nix)
    vulkan-tools
  ];
}
