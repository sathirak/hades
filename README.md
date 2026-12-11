# Hades

NixOS system configuration for the **hades** machine, managed as a Nix flake.
Each component lives in its own flat file.

## Layout

| File | Purpose |
| --- | --- |
| `flake.nix` | Defines `nixosConfigurations.nixos` and wires the modules together. |
| `flake.lock` | Pinned input revisions. |
| `hardware.nix` | Disks/filesystems, kernel modules, platform, CPU microcode, Bluetooth radio. |
| `compute.nix` | Graphics stack and the NVIDIA driver (GTX 1050 Ti, legacy 580). |
| `networking.nix` | Hostname and NetworkManager (Ethernet/WiFi). |
| `security.nix` | polkit, GNOME keyring, PAM, real-time scheduling. |
| `services.nix` | GDM/GNOME session, theming, portals, OpenRGB/DeepCool daemons, audio, printing, default apps, macOS-style keybindings. |
| `system.nix` | Boot, locale/time, session environment, fonts, system packages, Nix settings. |
| `users.nix` | The `hades` user and fish login shell. |
| `games.nix` | Gaming: Steam, Lutris, Wine and game dependencies. |
| `home.nix` | Home Manager configuration for user `hades`. |
| `pkgs/` | Locally packaged themes (MacTahoe GTK and icon themes). |

## Desktop

- **GNOME 50** (Wayland) on `nixos-26.05`, started by **GDM**
  (`services.displayManager.gdm.enable` in `services.nix`).
- macOS-style shortcuts (Super as Command) are set in `services.nix`.

## Identity

- Hostname: `hades`
- User: `hades` (home directory `/home/hades`)

## Defaults

| Thing | Choice |
| --- | --- |
| Shell | `fish` |
| Terminal | `ghostty` (`xdg.terminal-exec`, `TERMINAL=ghostty`) |
| Browser | `helium` (`xdg.mime.defaultApplications`, `BROWSER=helium`) |
| Editor | `nvim` (`EDITOR` / `VISUAL`) |

## Apply changes

The repo lives at `/home/Projects/hades`. The `nixup` command is a thin
wrapper around `nixos-rebuild`:

```bash
nixup
```

which runs:

```bash
sudo nixos-rebuild switch --flake /home/Projects/hades#nixos
```

## Remote usage

The configuration is self-contained, so it can be built from GitHub directly:

```bash
sudo nixos-rebuild switch --flake github:sathirak/hades#nixos
```
