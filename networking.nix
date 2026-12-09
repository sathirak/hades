# Networking: hostname and the NetworkManager stack (WiFi, Ethernet, VPNs).
{ ... }:

{
  networking.hostName = "hades";
  networking.networkmanager.enable = true;

  # Athena (the local app in ~/Projects/athena) listens on these ports:
  #   7001 ui · 7002 http · 7003 websocket · 7004 cronos status
  # Open them so other devices on the same network can reach it.
  networking.firewall.allowedTCPPorts = [
    7001
    7002
    7003
    7004
  ];
}
