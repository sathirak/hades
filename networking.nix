# Networking: hostname and the NetworkManager stack (WiFi, Ethernet, VPNs).
{ ... }:

{
  networking.hostName = "hades";
  networking.networkmanager.enable = true;
}
