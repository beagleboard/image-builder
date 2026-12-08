#!/bin/bash

export apt_proxy=192.168.1.10:3142/

config=bb.org-debian-trixie-base-v6.12-ti-arm64-k3-j721e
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

	echo "sudo ./setup_sdcard.sh --img-${filesize} bbai64-${export_filename} --dtb bbai64-swap"
	sudo ./setup_sdcard.sh --img-${filesize} bbai64-${export_filename} --dtb bbai64-swap
	after_sdcard

	cd ../

	r_description="no desktop environment"

	r_board="BeagleBone AI-64"
	r_processor="TI TDA4VM"
	r_devices="beagle-tda4vm"

	r_name="v6.12.x-ti Minimal"
	device="bbai64" ; compress_snapshot_image

	rm -rf ${tempdir} || true
	cd ../
else
	echo "failure"
	exit 2
fi
#
