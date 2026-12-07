# NixOS system configuration — managed from ~/.config/nix-hades
# Apply with: nixup

{ config, lib, pkgs, ... }:

let
  macTahoe = pkgs.callPackage ./pkgs/mac-tahoe-gtk-theme.nix { };
  macTahoeIcons = pkgs.callPackage ./pkgs/mac-tahoe-icon-theme.nix { };
  viperRgb = pkgs.callPackage ./pkgs/viper-rgb.nix { };

  # Warm white for the motherboard lighting (RGB, a soft ~3000 K tint)
  moboWarmWhite = "FFD9B0";
in
{
  imports = [
    ./hardware-configuration.nix
  ];

  # Boot
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Toshiba 1TB HDD
  fileSystems."/mnt/data" = {
    device = "/dev/disk/by-uuid/a31539fe-ace4-4873-a94f-4ea5e29491b0";
    fsType = "ext4";
  };

  # Networking
  networking.hostName = "hades";
  networking.networkmanager.enable = true;

  # Locale / time
  time.timeZone = "Asia/Colombo";
  i18n.defaultLocale = "en_US.UTF-8";

  # Desktop: GNOME (50.x on nixos-26.05) via GDM
  services.displayManager.gdm.enable = true;

  # Skip the gnome-initial-setup first-run wizard
  services.gnome.gnome-initial-setup.enable = false;

  # dconf backend for GNOME settings
  programs.dconf.enable = true;

  # Build the icon theme caches (needed for the MacTahoe icon theme to be
  # looked up efficiently; off by default when there is no X11 server)
  gtk.iconCache.enable = true;

  # MacTahoe GTK theme (system-wide default for all users)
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
      // import ./keybindings.nix { inherit lib; };
    }
  ];

  # Keep XKB options for console / XWayland without enabling a full X desktop
  services.xserver.xkb = {
    layout = "us";
    variant = "";
    options = "caps:escape";
  };
  console.useXkbConfig = true;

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

  security.polkit.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.gdm.enableGnomeKeyring = true;

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # ASUS Aura RGB lighting (TUF GAMING X570-PLUS) — run the OpenRGB SDK
  # server and switch the lighting off, see openrgb-disable-rgb below.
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

  # Patriot Viper RGB memory (2x16 GB Patriot Viper DDR4-3600) — the RAM
  # lighting is driven by a controller on the SMBus that OpenRGB does not
  # auto-detect, so it is addressed directly.
  boot.kernelModules = [
    "i2c-dev"
    "i2c-piix4"
  ];

  systemd.services.patriot-viper-rgb = {
    description = "Patriot Viper RGB memory lighting";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${viperRgb}/bin/viper-rgb-daemon";
      # Plain white. Change R/G/B for another colour.
      Environment = [
        "VIPER_RGB_R=255"
        "VIPER_RGB_G=255"
        "VIPER_RGB_B=255"
      ];
      Restart = "always";
      RestartSec = "10s";
    };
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
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # User
  users.users.hades = {
    isNormalUser = true;
    description = "hades";
    extraGroups = [ "networkmanager" "wheel" "video" "audio" "input" ];
    shell = pkgs.fish;
  };
  programs.fish.enable = true;

  nixpkgs.config.allowUnfree = true;

  # Run generic Linux binaries (Cursor agent, AppImages, etc.)
  programs.nix-ld.enable = true;

  # Graphics
  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true;

  # NVIDIA GTX 1050 Ti (Pascal / GP107) — proprietary driver required
  # 595+ ignores Pascal; use 580.xx legacy. open=false (open module is Turing+).
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    open = false;
    modesetting.enable = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
    # Helps suspend/resume on laptops/desktops with this card
    powerManagement.enable = true;
  };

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

  environment.sessionVariables = {
    BROWSER = "helium";
    TERMINAL = "ghostty";
    EDITOR = "nvim";
    VISUAL = "nvim";
    # GNOME Shell keeps its GSettings schemas (org.gnome.shell.keybindings,
    # org.gnome.shell.app-switcher, ...) in its own gsettings-schemas
    # directory. gnome-control-center needs them for Keyboard ▸ shortcuts and
    # the Multitasking panel and crashes without them. The NixOS GNOME
    # desktop module normally adds this for every session package, but this
    # setup manages the GNOME session manually, so add it here.
    XDG_DATA_DIRS = [ "${pkgs.gnome-shell}/share/gsettings-schemas/${pkgs.gnome-shell.name}" ];
    # NVIDIA + Wayland
    LIBVA_DRIVER_NAME = "nvidia";
    GBM_BACKEND = "nvidia-drm";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    # OpenTUI (opencode) talks to the X11/Wayland clipboard by dlopen()ing
    # libxcb and libwayland-client. On NixOS both live in the store and are
    # not on the dynamic loader path, so every clipboard backend reports
    # "unsupported" ("Clipboard read is not supported on this system").
    # GNOME has no data-control protocol, so the X11 fallback via XWayland
    # is the one that matters there.
    LD_LIBRARY_PATH = lib.makeSearchPathOutput "out" "lib" [
      pkgs.libxcb
      pkgs.wayland
    ];
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.caskaydia-cove
    material-symbols
    rubik
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];

  environment.systemPackages = with pkgs; [
    ghostty
    vim
    neovim
    # Neovim config helpers (Telescope / treesitter)
    fzf
    ripgrep
    fd
    tree-sitter
    gcc # tree-sitter builds parsers with `cc`
    git
    gh
    lazygit
    tig
    wget
    curl
    htop
    parted
    psmisc
    usbutils
    pciutils
    qbittorrent

    # GNOME
    gnome-shell
    gnome-session
    gnome-control-center
    gnome-tweaks
    adw-gtk3
    gnome-themes-extra
    papirus-icon-theme
    papirus-folders
    bibata-cursors
    glib # gsettings
    polkit_gnome

    # MacTahoe GTK theme (macOS Tahoe look)
    macTahoe.macTahoeGtkThemeDark
    macTahoe.macTahoeGtkThemeLight

    # MacTahoe icon theme + MacTahoe cursors
    macTahoeIcons

    # Shell & everyday tools
    fish
    starship
    fastfetch
    btop
    micro
    nautilus # GNOME Files
    wl-clipboard
    cliphist
    swappy
    grim
    slurp
    pwvucontrol
    libnotify
    jq
    trash-cli
    bat
    eza
    zoxide
    direnv
    gammastep
    bluez
    bluez-tools
    playerctl

    (pkgs.writeShellScriptBin "nixup" ''
      set -euo pipefail
      exec sudo nixos-rebuild switch --flake /home/hades/.config/nix-hades#nixos "$@"
    '')
  ];

  # Modern Nix CLI
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  system.stateVersion = "26.05";
}
