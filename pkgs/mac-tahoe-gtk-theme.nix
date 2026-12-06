# MacTahoe GTK theme (macOS Tahoe look for GTK desktops)
# Upstream: https://github.com/vinceliuice/MacTahoe-gtk-theme
#
# Not packaged in nixpkgs, so it is built here from the upstream release
# artifacts. The tarballs are fetched from the upstream repository at a
# pinned release tag and verified by content hash, so the result is fully
# reproducible: same inputs -> same store paths on every machine.

{ lib, stdenvNoCC, fetchurl, xz }:

let
  version = "2026-09-10";

  baseUrl = "https://raw.githubusercontent.com/vinceliuice/MacTahoe-gtk-theme/${version}/release";

  mkTheme =
    { variant, hash }:
    stdenvNoCC.mkDerivation {
      pname = "mac-tahoe-gtk-theme-${lib.strings.toLower variant}";
      inherit version;

      src = fetchurl {
        url = "${baseUrl}/MacTahoe-${variant}.tar.xz";
        inherit hash;
      };

      dontUnpack = true;
      nativeBuildInputs = [ xz ];

      installPhase = ''
        runHook preInstall

        themeDir="$out/share/themes/MacTahoe-${variant}"
        mkdir -p "$themeDir"
        xz -dc "$src" | tar -x --strip-components=1 -C "$themeDir"

        # The upstream metatheme points at a cursor theme that it does not ship
        # ("MACTAHOE-cursors"). The MacTahoe cursors are part of the MacTahoe
        # icon theme, so point the metatheme at that one.
        sed -i "s/^CursorTheme=.*/CursorTheme=MacTahoe/" "$themeDir/index.theme"

        runHook postInstall
      '';

      meta = {
        description = "MacTahoe ${variant} GTK theme — a macOS Tahoe look for GTK desktops";
        homepage = "https://github.com/vinceliuice/MacTahoe-gtk-theme";
        license = lib.licenses.gpl3Plus;
        platforms = lib.platforms.linux;
      };
    };
in
{
  macTahoeGtkThemeDark = mkTheme {
    variant = "Dark";
    hash = "sha256-COgW5TUiR5VdHPpktErwru53z7xStStPTUvs9lDPXhU=";
  };

  macTahoeGtkThemeLight = mkTheme {
    variant = "Light";
    hash = "sha256-z7xZJ3G0h+UTdfKNSj0ly5TTq6quzlfWs3HYGG0wiZE=";
  };
}
