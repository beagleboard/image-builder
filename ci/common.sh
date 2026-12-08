#!/bin/bash

# Shared helpers for ci/daily-*.sh, sourced with: source "$(dirname "$0")/common.sh"

after_sdcard () {
	mv ./*.img ../
	cp -v ./syft.spdx.json.xz ../ || true
	cp -v ./syft.cdx.json.xz ../ || true
}
