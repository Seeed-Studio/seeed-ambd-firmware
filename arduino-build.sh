#!/bin/bash
PROJECT=seeed-ambd-firmware
BOARD=realtek:AmebaD:ameba_rtl8721d
COMMAND=$1
PORT=$2
CRTDIR=$(pwd)

#easylogger
INCLUDE+=" -I$CRTDIR/src/easylogger"
INCLUDE+=" -I$CRTDIR/src/easylogger/inc"

#ble
INCLUDE+=" -I$CRTDIR/src/ble"

#wifi
INCLUDE+=" -I$CRTDIR/src/wifi"

#esp_lib
INCLUDE+=" -I$CRTDIR/src/esp_lib"

#erpc
INCLUDE+=" -I$CRTDIR/src/erpc"

#erpc_shim
INCLUDE+=" -I$CRTDIR/src/erpc_shim"

#mdns
INCLUDE+=" -I$CRTDIR/src/mDNS"

FLAGS+=""


if [ "$COMMAND" = "--build" ];
then
	echo "Building $PROJECT"
	# ci/build-firmware.sh passes the private TLS archive through these variables.
	extra=()
	if [ -n "${ARDUINO_EXTRA_ARCHIVES:-}" ]; then
		extra+=(--build-property "compiler.ameba.ar.list=$ARDUINO_EXTRA_ARCHIVES")
	fi
	exec arduino-cli compile --fqbn "$BOARD" \
		--build-property "build.extra_flags=$INCLUDE $FLAGS${ARDUINO_EXTRA_FLAGS:-}" "${extra[@]}" .
elif [ "$COMMAND" = "--flash" ];
then
	arduino-cli upload  --fqbn $BOARD -p $PORT
elif [ "$COMMAND" = "--all" ];
then
	arduino-cli compile --fqbn  $BOARD --verbose --build-property build.extra_flags="$INCLUDE $FLAGS" $PROJECT
	status=$?
	[ $status -eq 0 ] && arduino-cli upload  --fqbn $BOARD --port $PORT
else
	echo "Nothing to do for target"
fi
