# #!/bin/bash
set -euo pipefail

ODIN=odin
ARM=arm-none-eabi
PICOTOOL=bin/picotool_linux_amd64.bin
OUT=out/

mkdir -p "$OUT"

echo "[build]"

$ODIN build firmware \
  -out:"$OUT/firmware.o" \
  -o:size \
  -build-mode:obj \
  -target:freestanding_arm32 \
  -target-features:thumb-mode \
  -microarch:cortex-m33 \
  -bedrock \
  -no-entry-point

$ARM-ld \
  -T firmware/rp2350/link.ld \
  --gc-sections \
  -Map="$OUT/firmware.map" \
  -o "$OUT/firmware.elf" "$OUT/firmware.o"

echo "[flash]"

$PICOTOOL load -x $OUT/firmware.elf
