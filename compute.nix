# Compute: the graphics stack and the GPU driver.
#
# NVIDIA GTX 1050 Ti (Pascal / GP107).
{ config, ... }:

{
  # Graphics (32-bit enabled for the legacy NVIDIA driver)
  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true;

  # Proprietary driver required: 595+ ignores Pascal, use 580.xx legacy.
  # open=false (the open module is Turing+).
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    open = false;
    modesetting.enable = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
    # Helps suspend/resume on laptops/desktops with this card
    powerManagement.enable = true;
  };
}
