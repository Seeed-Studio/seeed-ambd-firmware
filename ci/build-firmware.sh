#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
work=$(mktemp -d)
echo "Build environment: $work"
export ARDUINO_DIRECTORIES_DATA="$work/data"
export ARDUINO_DIRECTORIES_DOWNLOADS="$work/downloads"
export ARDUINO_DIRECTORIES_USER="$work/user"
export ARDUINO_BOARD_MANAGER_ADDITIONAL_URLS=https://files.seeedstudio.com/arduino/package_realtek.com_amebad_index.json

arduino-cli core update-index
arduino-cli core install realtek:AmebaD@3.0.5

# Keep the package's tool dependencies but use Seeed's board support files.
core="$ARDUINO_DIRECTORIES_DATA/packages/realtek/hardware/AmebaD/3.0.5"
mv "$core" "$work/package-core"
git init -q "$core"
git -C "$core" fetch -q --depth 1 https://github.com/Seeed-Studio/ArduinoCore-ambd.git f81bca75e433e35b2d27cadd178596888940fb5a
git -C "$core" checkout -q --detach FETCH_HEAD

tools="$ARDUINO_DIRECTORIES_DATA/packages/realtek/tools/ameba_d_tools/1.0.4"
images=(km0_boot_all.bin km4_boot_all.bin km0_km4_image2.bin)
# A packaged image must not mask missing post-build output.
for image in "${images[@]}"; do rm -f "$tools/$image"; done
bash arduino-build.sh --build

cd "$tools"
for image in "${images[@]}"; do
  if [[ ! -s "$image" ]]; then echo "Missing or empty image: $image" >&2; exit 1; fi
done
echo "Firmware images: $tools"
sha256sum "${images[@]}"
