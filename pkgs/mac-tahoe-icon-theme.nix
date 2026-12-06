# MacTahoe icon theme (macOS Tahoe look for desktop icons)
# Upstream: https://github.com/vinceliuice/MacTahoe-icon-theme
#
# Not packaged in nixpkgs. The upstream project does not publish prebuilt
# tarballs for this theme, so the icon theme is built from the pinned upstream
# source tree (release tag + content hash) by running its own install.sh in the
# Nix sandbox. The script only copies/links files, it does no network access,
# so the result is hermetic and reproducible.
#
# Provides:
#   $out/share/icons/MacTahoe         icon theme (+ MACTAHOE cursors)
#   $out/share/icons/MacTahoe-light   light variant
#   $out/share/icons/MacTahoe-dark    dark variant

{ lib, stdenvNoCC, fetchFromGitHub, gtk3 }:

stdenvNoCC.mkDerivation {
  pname = "mac-tahoe-icon-theme";
  version = "2026-09-10";

  src = fetchFromGitHub {
    owner = "vinceliuice";
    repo = "MacTahoe-icon-theme";
    rev = "2026-09-10"; # upstream release tag
    hash = "sha256-NAahlBOYub0QlqkYStamoCbyWh+H5JG/iFm4Ws9EU3A=";
  };

  nativeBuildInputs = [ gtk3 ];

  dontConfigure = true;

  installPhase = ''
    runHook preInstall

    # The icon cache step of the upstream script aborts the build on some
    # symlinked theme dirs — make it non-fatal, caches are regenerated below.
    sed -i '/gtk-update-icon-cache/ s|$| \|\| true|' install.sh

    mkdir -p "$out/share/icons"
    bash install.sh --dest "$out/share/icons" --name MacTahoe

    # (Re)generate the icon theme caches
    for theme in "$out"/share/icons/MacTahoe*; do
      gtk-update-icon-cache -f "$theme" || true
    done

    runHook postInstall
  '';

  meta = {
    description = "MacTahoe icon theme — a macOS Tahoe look for desktop icons";
    homepage = "https://github.com/vinceliuice/MacTahoe-icon-theme";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
  };
}
