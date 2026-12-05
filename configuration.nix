# NixOS system configuration — managed from ~/.config/nix-athena
# Apply with: nixup

{ config, pkgs, ... }:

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
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Locale / time
  time.timeZone = "Asia/Colombo";
  i18n.defaultLocale = "en_US.UTF-8";

  # Desktop: Hyprland (Caelestia) via greetd
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd start-hyprland";
        user = "greeter";
      };
    };
  };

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
      xdg-desktop-portal-gtk
      xdg-desktop-portal-hyprland
    ];
  };

  security.polkit.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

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
  users.users.athena = {
    isNormalUser = true;
    description = "athena";
    extraGroups = [ "networkmanager" "wheel" "video" "audio" "input" ];
    shell = pkgs.fish;
  };
  programs.fish.enable = true;

  nixpkgs.config.allowUnfree = true;

  # Run generic Linux binaries (Cursor agent, AppImages, etc.)
  programs.nix-ld.enable = true;

  # Graphics (needed for Steam / 32-bit games)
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

  # Steam
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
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
  };

  environment.sessionVariables = {
    BROWSER = "helium";
    TERMINAL = "ghostty";
    EDITOR = "nvim";
    VISUAL = "nvim";
    NIXOS_OZONE_WL = "1";
    # NVIDIA + Wayland / Hyprland
    LIBVA_DRIVER_NAME = "nvidia";
    GBM_BACKEND = "nvidia-drm";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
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
    wget
    curl
    htop
    parted
    psmisc
    usbutils
    pciutils
    lutris
    protonup-qt
    wineWowPackages.stable
    qbittorrent

    # Caelestia / Hyprland deps
    foot
    fish
    thunar
    starship
    fastfetch
    btop
    micro
    adw-gtk3
    papirus-icon-theme
    papirus-folders
    bibata-cursors
    rose-pine-hyprcursor
    hyprcursor
    wl-clipboard
    wtype # Win+C / Win+V send Ctrl+C/V into focused apps
    hyprlandPlugins.hyprspace
    (pkgs.writeShellScriptBin "load-hyprspace" ''
      set -euo pipefail
      plugin="${pkgs.hyprlandPlugins.hyprspace}/lib/libhyprspace.so"
      if ! hyprctl plugin list 2>/dev/null | grep -q Hyprspace; then
        hyprctl plugin load "$plugin"
      fi
    '')
    (pkgs.writeShellScriptBin "caelestia-launcher" ''
      set -euo pipefail
      fs="$(hyprctl activewindow -j 2>/dev/null | ${pkgs.jq}/bin/jq -r '.fullscreen // 0')"
      if [ "$fs" = "2" ]; then
        hyprctl dispatch 'hl.dsp.window.fullscreen({mode="fullscreen"})' >/dev/null || true
        sleep 0.05
      fi
      exec caelestia shell drawers toggle launcher
    '')
    cliphist
    hyprpicker
    swappy
    grim
    slurp
    pwvucontrol
    polkit_gnome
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
    glib # gsettings
    gnome-themes-extra
    tuigreet

    (pkgs.writeShellScriptBin "nixup" ''
      set -euo pipefail
      exec sudo nixos-rebuild switch --flake /home/athena/.config/nix-athena#nixos "$@"
    '')
  ];

  # Modern Nix CLI
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  system.stateVersion = "26.05";
}
