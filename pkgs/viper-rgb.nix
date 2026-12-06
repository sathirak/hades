# Control the RGB lighting of Patriot Viper RGB memory.
#
# The upstream tools cannot drive these modules: OpenRGB's Patriot Viper RAM
# driver only auto-detects modules whose SPD manufacturer field matches a
# specific string, and Patriot writes a different one, so the controller is
# never exposed. This talks to the controller (I2C address 0x77 on the PIIX4
# SMBus) directly, using the register protocol OpenRGB documents.

{ lib, stdenvNoCC, i2c-tools, makeWrapper }:

stdenvNoCC.mkDerivation {
  pname = "viper-rgb";
  version = "1.0.0";

  nativeBuildInputs = [ makeWrapper ];

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin"
    cp ${./viper-rgb.sh} "$out/bin/viper-rgb"
    cp ${./viper-rgb-daemon.sh} "$out/bin/viper-rgb-daemon"
    chmod +x "$out/bin/viper-rgb" "$out/bin/viper-rgb-daemon"
    wrapProgram "$out/bin/viper-rgb" --prefix PATH : ${lib.makeBinPath [ i2c-tools ]}
    wrapProgram "$out/bin/viper-rgb-daemon" --prefix PATH : ${lib.makeBinPath [ i2c-tools ]}

    runHook postInstall
  '';

  meta = {
    description = "Control the RGB lighting of Patriot Viper RGB memory";
    homepage = "https://github.com/OpenRGB/OpenRGB";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
  };
}
