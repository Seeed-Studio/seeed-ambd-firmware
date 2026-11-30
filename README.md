# Seeed RTL872X RPC firmware  [![Build firmware](https://github.com/Seeed-Studio/seeed-ambd-firmware/actions/workflows/firmware.yml/badge.svg?branch=master)](https://github.com/Seeed-Studio/seeed-ambd-firmware/actions/workflows/firmware.yml)

## Introduction

The RPC HTTPS client supports modern TLS 1.2 for Wio Terminal. See
[build, host initialization and flashing instructions](docs/modern-tls.md).
Firmware images and build manifests are generated locally and are not checked
into this source tree.
The custom firmware requires SAMD51 hardware entropy and UTC provisioning
before HTTPS; existing Wi-Fi RPC method IDs are retained.
See the [validation record](docs/validation.md) for native test results and the
completed Wio Terminal certificate-verification matrix.

This RTL87XX [RPC](https://github.com/EmbeddedRPC/eRPC) firmware export a RPC server interface through hardware SPI/UART port to MCU.  

## How to compile 
GitHub Actions compiles the checked-out firmware on pushes and pull requests, and uploads the three RTL8720DN images with their SHA-256 sums as the `firmware-images` build artifact. To run it manually, select **Actions > Build firmware > Run workflow**. Pushing a `v*` tag additionally publishes the packaged images as a GitHub **pre-release**; verify it on a device, then clear the pre-release flag on the release page. Nothing is flashed automatically.

To build locally on x86-64 Linux, install Git, Node.js 20 or newer and [Arduino CLI](https://arduino.github.io/arduino-cli/installation/) 1.6.0. From a checkout named `seeed-ambd-firmware` with no spaces in its path, run the same command as CI:

```sh
bash ci/build-firmware.sh
```

The script installs the pinned toolchain and Seeed board core in a fresh temporary directory, without replacing your Arduino installation. When the checkout contains `tools/tls/` (the private TLS client), it builds that library first and links it next to the vendor Mbed TLS archive. The three images and `SHA256SUMS` are copied to `dist/` in the checkout; the log prints the temporary build environment, which you can remove afterwards.

### flash

```sh
./arduino-build.sh --flash /dev/tty***
````

-----
This software RPC server section is written by Seeed Studio
and is licensed under The MIT License. Check License.txt for more information.

Contributing to this software is warmly welcomed. You can do this basically by
forking, committing modifications and then pulling requests (follow the links above
for operating guide). Adding change log and your contact into file header is encouraged.
Thanks for your contribution.

