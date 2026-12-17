#!/bin/bash
set -euo pipefail

# Prefer an active iPhone, otherwise boot one from an installed iOS 18+ runtime.
device=${DEVICE_ID:-$(xcrun simctl list devices available | awk '
    /^-- / { eligible = ($2 == "iOS" && $3 + 0 >= 18) }
    eligible && /iPhone/ {
        id = $(NF-1)
        gsub(/[()]/, "", id)
        if (!first) first = id
        if (/Booted/) { first = id; exit }
    }
    END { print first }
')}
if [[ -z "$device" ]]; then
    echo "Install an iPhone simulator with iOS 18 or later in Xcode." >&2
    exit 1
fi

xcrun simctl bootstatus "$device" -b
build=(xcodebuild -scheme FieldLog -configuration Debug -derivedDataPath .build
       -destination "platform=iOS Simulator,id=$device")
if [[ "$1" == test ]]; then
    "${build[@]}" -only-testing:FieldLogTests -parallel-testing-enabled NO test
else
    "${build[@]}" -quiet build
    open -a Simulator --args -CurrentDeviceUDID "$device"
    xcrun simctl install "$device" .build/Build/Products/Debug-iphonesimulator/FieldLog.app
    xcrun simctl launch --terminate-running-process "$device" com.vaibhav.FieldLog
fi
