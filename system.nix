# System: boot, locale, session environment, fonts, system packages and the
# Nix daemon settings.
{ config, lib, pkgs, ... }:

let
  macTahoe = pkgs.callPackage ./pkgs/mac-tahoe-gtk-theme.nix { };
  macTahoeIcons = pkgs.callPackage ./pkgs/mac-tahoe-icon-theme.nix { };
in
{
  # Boot
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Locale / time
  time.timeZone = "Asia/Colombo";
  i18n.defaultLocale = "en_US.UTF-8";

  # Keep XKB options for console / XWayland without enabling a full X desktop
  services.xserver.xkb = {
    layout = "us";
    variant = "";
    options = "caps:escape";
  };
  console.useXkbConfig = true;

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

  # Unfree packages are needed (Helium is a Chromium fork, NVIDIA driver)
  nixpkgs.config.allowUnfree = true;

  # Run generic Linux binaries (Cursor agent, AppImages, etc.)
  programs.nix-ld.enable = true;

  # Modern Nix CLI
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  system.stateVersion = "26.05";
}
