# Seeed RTL872X RPC firmware  [![Build firmware](https://github.com/Seeed-Studio/seeed-ambd-firmware/actions/workflows/firmware.yml/badge.svg?branch=master)](https://github.com/Seeed-Studio/seeed-ambd-firmware/actions/workflows/firmware.yml)

## Introduction

This RTL87XX [RPC](https://github.com/EmbeddedRPC/eRPC) firmware export a RPC server interface through hardware SPI/UART port to MCU.  

## How to compile 
GitHub Actions compiles the checked-out firmware on pushes and pull requests. To run it manually, select **Actions > Build firmware > Run workflow**. The build checks all three RTL8720DN images and prints their SHA-256 hashes; it does not flash hardware or publish binaries.

To build locally on x86-64 Linux, install Git and [Arduino CLI](https://arduino.github.io/arduino-cli/installation/) 1.6.0. From a checkout named `seeed-ambd-firmware` with no spaces in its path, run the same command as CI:

```sh
bash ci/build-firmware.sh
```

The script installs the pinned toolchain and Seeed board core in a fresh temporary directory, without replacing your Arduino installation. The log prints the image directory. After copying the images you need, you can remove the printed build environment.

### flash

```sh
chmod +x build.sh
./build.sh --flash /dev/tty***
````

-----
This software RPC server section is written by Seeed Studio
and is licensed under The MIT License. Check License.txt for more information.

Contributing to this software is warmly welcomed. You can do this basically by
forking, committing modifications and then pulling requests (follow the links above
for operating guide). Adding change log and your contact into file header is encouraged.
Thanks for your contribution.

