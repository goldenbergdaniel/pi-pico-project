# #!/bin/bash
set -euo pipefail

export PICO_SDK_PATH="ext/pico-sdk"

ODIN=${ODIN:-odin}
ARM=arm-none-eabi
OUT=out/
ELF=$OUT/firmware.elf

mkdir -p "$OUT"

"$ODIN" build firmware \
  -out:"$OUT/firmware.o" \
  -o:size \
  -build-mode:obj \
  -target:freestanding_arm32 \
  -target-features:thumb-mode \
  -microarch:cortex-m33 \
  -bedrock \
  -no-entry-point

$ARM-ld -T firmware/rp2/link.ld --gc-sections -Map="$OUT/firmware.map" -o "$ELF" "$OUT/firmware.o"

./picotool load -x $OUT/firmware.elf
