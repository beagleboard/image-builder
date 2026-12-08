#!/bin/bash

export apt_proxy=192.168.1.10:3142/

config=bb.org-debian-trixie-base-v6.12-ti-arm64-k3-am62
filesize=8gb
rootfs="debian-arm64-13-base-v6.12-ti"

debian_short="Debian 13"
debian_long="Debian 13 (Trixie)"

source "$(dirname "$0")/common.sh"

if [ -d ./deploy ] ; then
	sudo rm -rf ./deploy || true
fi

touch .notar
touch .gitea.mirror
echo "./RootStock-NG.sh -c ${config}"
./RootStock-NG.sh -c ${config}

source .project

if [ -d ./deploy/${export_filename}/ ] ; then
	cd ./deploy/${export_filename}/

	echo "sudo ./setup_sdcard.sh --img-${filesize} beagleplay-${export_filename} --dtb beagleplay-swap"
	sudo ./setup_sdcard.sh --img-${filesize} beagleplay-${export_filename} --dtb beagleplay-swap
	after_sdcard

	echo "sudo ./setup_sdcard.sh --img-${filesize} pocketbeagle2-${export_filename} --dtb pocketbeagle2-swap"
	sudo ./setup_sdcard.sh --img-${filesize} pocketbeagle2-${export_filename} --dtb pocketbeagle2-swap
	after_sdcard

	cd ../

	r_board="BeaglePlay"
	r_processor="TI AM62"
	r_devices="beagle-am62"

	r_description="no desktop environment"

	r_name="v6.12.x-ti Minimal"
	device="beagleplay" ; compress_snapshot_image

	r_board="PocketBeagle 2"
	r_processor="TI AM62"
	r_devices="pocketbeagle2-am62"

	r_name="v6.12.x-ti Minimal"
	device="pocketbeagle2" ; compress_snapshot_image

	rm -rf ${tempdir} || true
	cd ../
else
	echo "failure"
	exit 2
fi
#
