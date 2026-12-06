# macOS-flavoured keyboard shortcuts for GNOME.
#
# Everything here uses GNOME's own keybinding mechanisms — no remapper
# (keyd / input-remapper) and no X11 hackery:
#
#   * org.gnome.desktop.wm.keybindings
#       → window management actions (close, fullscreen, ...)
#
#   * org.gnome.settings-daemon.plugins.media-keys
#       → "custom-keybindings" (the Settings ▸ Keyboard ▸ Custom Shortcuts
#         mechanism) and the "search" action, which gnome-settings-daemon
#         forwards to org.gnome.Shell.FocusSearch (the overview search).
#
# The Super key is used as the macOS "Command" key — that is where it sits
# physically on a Mac keyboard, and GNOME already maps it to Meta.

{ lib }:

let
  gv = lib.gvariant;

  # A custom shortcut: the (name, command, accelerator) tuple that
  # org.gnome.settings-daemon.plugins.media-keys expects.
  custom =
    name: command: accelerator:
    gv.mkTuple [
      (gv.mkString name)
      (gv.mkString command)
      (gv.mkString accelerator)
    ];
in
{
  "org/gnome/desktop/wm/keybindings" = {
    # Cmd+W — close the focused window (GNOME default: Alt+F4)
    close = [ "<Super>w" ];

    # Cmd+Ctrl+F — toggle fullscreen (not bound in GNOME by default)
    toggle-fullscreen = [ "<Super><Control>f" ];

    # Free up Super+Space for the Spotlight-like search below
    switch-input-source = [ "XF86Keyboard" ];
    switch-input-source-backward = [ "<Shift>XF86Keyboard" ];
  };

  "org/gnome/settings-daemon/plugins/media-keys" = {
    # Cmd+Space — Spotlight-like: opens the GNOME search overview
    search = [ "<Super>space" ];

    # Settings ▸ Keyboard ▸ Custom Shortcuts
    custom-keybindings = gv.mkArray [
      (custom "Terminal" "ghostty" "<Super>t")
      (custom "Files" "nautilus" "<Super>e")
      (custom "Browser" "helium" "<Super>b")
      (custom "Settings" "gnome-control-center" "<Super>comma")
    ];
  };
}
