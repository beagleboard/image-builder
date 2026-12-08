#!/bin/bash

export apt_proxy=192.168.1.10:3142/

config=bb.org-debian-bookworm-base-v5.10-ti-armhf-am335x
filesize=4gb
rootfs="debian-armhf-12-base-v5.10-ti"

debian_short="Debian 12"
debian_long="Debian 12 (Bookworm)"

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

	echo "sudo ./setup_sdcard.sh --img-${filesize} am335x-${export_filename} --dtb beaglebone-fat-swap"
	sudo ./setup_sdcard.sh --img-${filesize} am335x-${export_filename} --dtb beaglebone-fat-swap
	after_sdcard

	cd ../

	r_description="no desktop environment"

	r_name="v5.10.x-ti (Old Compatible)"

	r_board="BeagleBone Black"
	r_processor="TI AM335x"
	r_devices="beagle-am335"

	device="am335x" ; compress_snapshot_image

	rm -rf ${tempdir} || true
	cd ../
else
	echo "failure"
	exit 2
fi
#
