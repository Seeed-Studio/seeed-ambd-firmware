#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
repo=$(pwd)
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

# The RPC TLS client (src/wifi/wifi_ssl_client.c) is built from tools/tls into its own
# archive and linked next to the vendor Mbed TLS 2.4 library. Trees without it skip this.
extra_flags=""
extra_archives=""
if [[ -f tools/tls/build.mjs ]]; then
  toolchain="$ARDUINO_DIRECTORIES_DATA/packages/realtek/tools/ameba_d_asdk_toolchain/1.0.1"
  source_archive="$work/mbedtls-3.6.7.tar.bz2"
  # build.mjs verifies the archive's SHA-256 but only knows how to download with curl.exe.
  curl --fail --location --retry 3 --silent --show-error --output "$source_archive" \
    https://github.com/Mbed-TLS/mbedtls/releases/download/mbedtls-3.6.7/mbedtls-3.6.7.tar.bz2
  node tools/tls/build.mjs --toolchain "$toolchain/bin" --core "$core" --out "$work/tls" --archive "$source_archive"
  extra_flags=" -I$work/tls/include"
  # platform.txt uses CRLF; drop the CR and the quotes, which arduino-cli on Linux mis-splits.
  extra_archives="$(tr -d '\r' < "$core/platform.txt" | grep -m1 '^compiler\.ameba\.ar\.list=' | sed 's/^compiler\.ameba\.ar\.list=//' | tr -d '"') $work/tls/lib_wio_mbedtls367.a"
fi
export ARDUINO_EXTRA_FLAGS="$extra_flags"
export ARDUINO_EXTRA_ARCHIVES="$extra_archives"

tools="$ARDUINO_DIRECTORIES_DATA/packages/realtek/tools/ameba_d_tools/1.0.4"
images=(km0_boot_all.bin km4_boot_all.bin km0_km4_image2.bin)
# A packaged image must not mask missing post-build output.
for image in "${images[@]}"; do rm -f "$tools/$image"; done
bash arduino-build.sh --build

for image in "${images[@]}"; do
  if [[ ! -s "$tools/$image" ]]; then echo "Missing or empty image: $tools/$image" >&2; exit 1; fi
done
# Collect the images next to the source so CI can package them; dist/ is git-ignored.
dist="$repo/dist"
rm -rf "$dist"
mkdir -p "$dist"
for image in "${images[@]}"; do cp "$tools/$image" "$dist/"; done
(cd "$dist" && sha256sum "${images[@]}" > SHA256SUMS)
echo "Firmware images: $dist"
cat "$dist/SHA256SUMS"
