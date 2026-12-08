#!/bin/bash

export apt_proxy=192.168.1.10:3142/

config=bb.org-debian-bookworm-base-v6.12-armhf-am335x
filesize=4gb
rootfs="debian-armhf-12-base-v6.12"

debian_short="Debian 12"
debian_long="Debian 12 (Bookworm)"

#https://www.kernel.org/category/releases.html
r_kernel="6.12"
r_support_date="Dec, 2028"
unset r_board_adv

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

	r_name="v${r_kernel}.x"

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
