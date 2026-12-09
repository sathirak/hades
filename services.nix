# Services: desktop session (GNOME/GDM), theming, portals, RGB/display
# hardware daemons, audio, printing and default applications.
{ config, lib, pkgs, ... }:

let
  macTahoe = pkgs.callPackage ./pkgs/mac-tahoe-gtk-theme.nix { };
  macTahoeIcons = pkgs.callPackage ./pkgs/mac-tahoe-icon-theme.nix { };

  # Warm white for the motherboard lighting (RGB, a soft ~3000 K tint)
  moboWarmWhite = "FFD9B0";

  # --- macOS-flavoured keyboard shortcuts -----------------------------------
  # Everything here uses GNOME's own keybinding mechanisms (no remapper):
  #
  #   * org.gnome.desktop.wm.keybindings
  #       → window management actions (close, fullscreen, ...)
  #
  #   * org.gnome.settings-daemon.plugins.media-keys
  #       → "search" (gnome-settings-daemon forwards it to
  #         org.gnome.Shell.FocusSearch, i.e. the overview search) and
  #         "custom-keybindings", the mechanism behind
  #         Settings ▸ Keyboard ▸ Custom Shortcuts.
  #
  # The Super key is used as the macOS "Command" key.
  #
  # Note (GNOME 45+): "custom-keybindings" is a list of GSettings *paths*,
  # and each shortcut lives in its own group below
  # /org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/ with
  # the keys name / command / binding.
  kbBase = "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings";

  customShortcut =
    index: name: command: accelerator:
    {
      path = "/${kbBase}/${toString index}/";
      group = "${kbBase}/${toString index}";
      attrs = {
        inherit name command;
        binding = accelerator;
      };
    };

  shortcuts = [
    (customShortcut 0 "Terminal" "ghostty" "<Super>t")
    (customShortcut 1 "Files" "nautilus" "<Super>e")
    (customShortcut 2 "Browser" "helium" "<Super>b")
    (customShortcut 3 "Settings" "gnome-control-center" "<Super>comma")
  ];

  keybindings = {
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
  // lib.listToAttrs (map (s: { name = s.group; value = s.attrs; }) shortcuts);
  # -------------------------------------------------------------------------
in
{
  # Desktop: GNOME (50.x on nixos-26.05) via GDM
  services.displayManager.gdm.enable = true;

  # Skip the gnome-initial-setup first-run wizard
  services.gnome.gnome-initial-setup.enable = false;

  # dconf backend for GNOME settings
  programs.dconf.enable = true;

  # Build the icon theme caches (needed for the MacTahoe icon theme to be
  # looked up efficiently; off by default when there is no X11 server)
  gtk.iconCache.enable = true;

  # MacTahoe GTK theme + macOS-style keybindings (system-wide, all users)
  programs.dconf.profiles.user.databases = [
    {
      settings = {
        "org/gnome/desktop/interface" = {
          gtk-theme = "MacTahoe-Dark";
          color-scheme = "prefer-dark";
          icon-theme = "MacTahoe";
          cursor-theme = "MacTahoe";
        };
      }
      // keybindings;
    }
  ];

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
    ];
    # xdg-desktop-portal >= 1.17 needs an explicit backend choice
    config = {
      gnome.default = [ "gnome" "gtk" ];
      common.default = [ "gnome" "gtk" ];
    };
  };

  services.blueman.enable = true;

  # ASUS Aura RGB lighting (TUF GAMING X570-PLUS) — OpenRGB SDK server plus
  # a unit that sets the motherboard lighting, see below.
  services.hardware.openrgb.enable = true;

  # The module binds the OpenRGB SDK server to 0.0.0.0 by default — keep it
  # on localhost only, it is not meant to be reachable from the network.
  systemd.services.openrgb.serviceConfig.ExecStart = lib.mkForce (
    lib.escapeShellArgs [
      (lib.getExe pkgs.openrgb)
      "--server"
      "--server-host"
      "127.0.0.1"
      "--server-port"
      (toString config.services.hardware.openrgb.server.port)
    ]
  );

  # ASUS Aura lighting of the motherboard (board LEDs and the RGB/ARGB
  # headers) — a calm static warm white instead of the usual rainbow.
  systemd.services.openrgb-motherboard-lighting = {
    description = "Set the ASUS Aura motherboard lighting to warm white";
    # Started on its own at boot and again whenever the OpenRGB server
    # (re)starts, so the lighting is always set
    wantedBy = [
      "multi-user.target"
      "openrgb.service"
    ];
    partOf = [ "openrgb.service" ];
    after = [ "openrgb.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "openrgb-motherboard-lighting" ''
        set -euo pipefail

        openrgb=${pkgs.openrgb}/bin/openrgb
        host=127.0.0.1
        port=${toString config.services.hardware.openrgb.server.port}

        # Wait for the OpenRGB SDK server to accept connections
        for _ in $(seq 1 60); do
          if (exec 3<>"/dev/tcp/$host/$port") 2>/dev/null; then
            exec 3<&- 3>&-
            break
          fi
          sleep 1
        done

        # Wait until the server has actually detected a controller — the
        # client happily talks to a server that has no devices yet
        for _ in $(seq 1 60); do
          if "$openrgb" --client "$host:$port" --list-devices 2>/dev/null \
            | grep -qE '^[0-9]+: '; then
            break
          fi
          sleep 1
        done

        # Static warm white on every zone of the Aura controller
        # (board LEDs, RGB header and ARGB header).
        "$openrgb" --client "$host:$port" --mode static --color ${moboWarmWhite}
      '';
    };
  };

  # DeepCool AK620 DIGITAL SE display on the CPU cooler
  services.hardware.deepcool-digital-linux = {
    enable = true;
    # Full dashboard (CPU + GPU info) instead of the temperature only
    extraArgs = [
      "--mode"
      "auto"
    ];
  };

  services.udev.extraRules = ''
    # DeepCool AK620 DIGITAL SE — HID raw access for the display
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3633", MODE="0666"
  '';

  # Power button: a single (or long) press shuts the machine down gracefully
  # through systemd (poweroff.target), not a hard cut.
  services.logind.settings.Login = {
    HandlePowerKey = "poweroff";
    HandlePowerKeyLongPress = "poweroff";
  };

  # Printing & audio
  services.printing.enable = true;
  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Gaming
  programs.steam.enable = true;

  # Helium browser (default)
  programs.helium.enable = true;

  # Ghostty terminal (default)
  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "com.mitchellh.ghostty.desktop" ];
  };

  xdg.mime.defaultApplications = {
    "text/html" = "helium.desktop";
    "application/xhtml+xml" = "helium.desktop";
    "x-scheme-handler/http" = "helium.desktop";
    "x-scheme-handler/https" = "helium.desktop";
    "x-scheme-handler/about" = "helium.desktop";
    "x-scheme-handler/unknown" = "helium.desktop";
    # File manager
    "inode/directory" = "org.gnome.Nautilus.desktop";
  };
}
