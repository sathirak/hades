# Security: polkit, the GNOME keyring and real-time scheduling.
{ ... }:

{
  security.polkit.enable = true;

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.gdm.enableGnomeKeyring = true;

  # Real-time scheduling for PipeWire (audio)
  security.rtkit.enable = true;
}
