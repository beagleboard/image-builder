#!/bin/bash

config=bb.org-debian-trixie-base-v6.6-ti-arm64-k3-am62
filesize=8gb
rootfs="debian-arm64-13-base-v6.6-ti"

debian_short="Debian 13"
debian_long="Debian 13 (Trixie)"

source "$(dirname "$0")/common.sh"

ci_build_rootfs

if [ -d ./deploy/${export_filename}/ ] ; then
	cd ./deploy/${export_filename}/

	ci_setup_sdcard osd625-brk --dtb am625-osd625-brk-swap

	cd ../

	r_board="OSD62-PM-BRK"
	r_processor="TI AM62"
	r_devices="octavo-osd62-pm-brk"

	r_description="no desktop environment"

	r_name="v6.6.x-ti Minimal"
	device="osd625-brk" ; compress_snapshot_image

	rm -rf ${tempdir} || true
	cd ../
else
	echo "failure"
	exit 2
fi
#
