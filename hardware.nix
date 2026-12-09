# Physical hardware: disks, kernel modules, platform, microcode and the
# Bluetooth radio. The GPU / graphics stack is in compute.nix.
#
# The storage/platform section is based on the output of
# nixos-generate-config (originally hardware-configuration.nix).

{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  # Storage
  fileSystems."/" = {
    device = "/dev/disk/by-uuid/98f2bd16-d5f1-4a9c-910c-46ae533e5646";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/2683-B531";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };

  # Toshiba 1TB HDD
  fileSystems."/mnt/data" = {
    device = "/dev/disk/by-uuid/a31539fe-ace4-4873-a94f-4ea5e29491b0";
    fsType = "ext4";
  };

  swapDevices = [ ];

  # Kernel / initrd
  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "ahci"
    "usbhid"
    "usb_storage"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ ];
  boot.extraModulePackages = [ ];

  # Platform
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  # Bluetooth radio (the blueman frontend lives in services.nix)
  hardware.bluetooth.enable = true;
}
