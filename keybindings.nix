# macOS-flavoured keyboard shortcuts for GNOME.
#
# Everything here uses GNOME's own keybinding mechanisms — no remapper
# (keyd / input-remapper) and no X11 hackery:
#
#   * org.gnome.desktop.wm.keybindings
#       → window management actions (close, fullscreen, ...)
#
#   * org.gnome.settings-daemon.plugins.media-keys
#       → "search" (gnome-settings-daemon forwards it to
#         org.gnome.Shell.FocusSearch, i.e. the overview search) and
#         "custom-keybindings", which is the mechanism behind
#         Settings ▸ Keyboard ▸ Custom Shortcuts.
#
# The Super key is used as the macOS "Command" key — that is where it sits
# physically on a Mac keyboard, and GNOME already maps it to Meta.
#
# Note on custom shortcuts (GNOME 45+): "custom-keybindings" is a list of
# GSettings *paths*, and every shortcut lives in its own group below
# /org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/ with the
# keys name / command / binding.

{ lib }:

let
  base = "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings";

  # A custom shortcut: the GSettings path, plus its name / command / binding.
  custom =
    index: name: command: accelerator:
    {
      path = "/${base}/${toString index}/";
      group = "${base}/${toString index}";
      attrs = {
        name = name;
        command = command;
        binding = accelerator;
      };
    };

  shortcuts = [
    (custom 0 "Terminal" "ghostty" "<Super>t")
    (custom 1 "Files" "nautilus" "<Super>e")
    (custom 2 "Browser" "helium" "<Super>b")
    (custom 3 "Settings" "gnome-control-center" "<Super>comma")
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
    custom-keybindings = map (s: s.path) shortcuts;
  };
}
# Each custom shortcut lives in its own group below
# /org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/
// lib.listToAttrs (map (s: { name = s.group; value = s.attrs; }) shortcuts)
