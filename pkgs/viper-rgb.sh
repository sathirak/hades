#!/usr/bin/env bash
#
# Control the RGB lighting of Patriot Viper RGB memory.
#
# The lighting controller sits at I2C address 0x77 on the Intel PIIX4 SMBus and
# speaks the register protocol that was reverse engineered for OpenRGB
# (Controllers/PatriotViperController). The controller is shared by all
# modules, LED n of every module is addressed by the same register.
#
# Register layout:
#   0xFF          start frame
#   0x01          direct/static colour mode
#   0x03          effect mode
#   0x30 + n      direct colour of LED n — the red value goes into this
#                 register, the blue value goes into the register named by the
#                 green value
#   0x35          apply the frame
#
# Environment:
#   VIPER_RGB_BUS   I2C bus to use (default 0)
#   VIPER_RGB_ADDR  controller address (default 0x77)
#   VIPER_RGB_LEDS  number of LEDs (default 10 = 2 modules x 5 LEDs)
#   VIPER_RGB_R     red   component of the colour, 0-255 (default 0)
#   VIPER_RGB_G     green component of the colour, 0-255 (default 0)
#   VIPER_RGB_B     blue  component of the colour, 0-255 (default 0)
#
# With the default (black) the RAM lighting is switched off.

set -euo pipefail

bus="${VIPER_RGB_BUS:-0}"
addr="${VIPER_RGB_ADDR:-0x77}"
leds="${VIPER_RGB_LEDS:-10}"
r="${VIPER_RGB_R:-0}"
g="${VIPER_RGB_G:-0}"
b="${VIPER_RGB_B:-0}"

hex() { printf '0x%02X' "$1"; }

# Start frame
i2cset -y "$bus" "$addr" 0xFF 0xFF b

# Direct (static) colour mode
i2cset -y "$bus" "$addr" 0x01 0x04 b

for ((i = 0; i < leds; i++)); do
  reg=$((0x30 + i))
  # Red into the LED register, blue into the register named by the green value
  i2cset -y "$bus" "$addr" "$(hex "$reg")" "$r" b
  i2cset -y "$bus" "$addr" "$(hex "$g")" "$b" b
done

# Apply the frame
i2cset -y "$bus" "$addr" 0x35 0x01 b
i2cset -y "$bus" "$addr" 0x00 0x00 b
