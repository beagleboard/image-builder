#!/bin/bash

export apt_proxy=192.168.1.10:3142/

config=bb.org-debian-trixie-iot-v6.18-k3-arm64
filesize=10gb
rootfs="debian-arm64-13-iot-v6.18-k3"

debian_short="Debian 13"
debian_long="Debian 13 (Trixie)"

#https://www.kernel.org/category/releases.html
r_kernel="6.18"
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

	echo "sudo ./setup_sdcard.sh --img-${filesize} bbai64-${export_filename} --dtb bbai64-swap"
	sudo ./setup_sdcard.sh --img-${filesize} bbai64-${export_filename} --dtb bbai64-swap
	after_sdcard

	echo "sudo ./setup_sdcard.sh --img-${filesize} beagleplay-${export_filename} --dtb beagleplay-swap"
	sudo ./setup_sdcard.sh --img-${filesize} beagleplay-${export_filename} --dtb beagleplay-swap
	after_sdcard

	#echo "sudo ./setup_sdcard.sh --img-${filesize} beagley-ai-${export_filename} --dtb beagley-ai"
	#sudo ./setup_sdcard.sh --img-${filesize} beagley-ai-${export_filename} --dtb beagley-ai
	#after_sdcard

	echo "sudo ./setup_sdcard.sh --img-${filesize} pocketbeagle2-${export_filename} --dtb pocketbeagle2-swap"
	sudo ./setup_sdcard.sh --img-${filesize} pocketbeagle2-${export_filename} --dtb pocketbeagle2-swap
	after_sdcard

	#echo "sudo ./setup_sdcard.sh --img-${filesize} pocketbeagle2-workshop-${export_filename} --dtb pocketbeagle2-swap --enable-load-pb2-workshop"
	#sudo ./setup_sdcard.sh --img-${filesize} pocketbeagle2-workshop-${export_filename} --dtb pocketbeagle2-swap --enable-load-pb2-workshop
	#after_sdcard

	cd ../

	r_description="no desktop environment"
	r_short_desc="IoT"

	#r_board="BeagleY-AI"
	#unset r_board_adv
	#r_processor="TI AM67A (J722S)"
	#r_devices="beagle-am67"

	#r_name="v${r_kernel}.x-k3 ${r_short_desc}"
	#device="beagley-ai" ; compress_snapshot_image

	r_board="BeagleBone AI-64"
	unset r_board_adv
	r_processor="TI TDA4VM"
	r_devices="beagle-tda4vm"

	r_name="v${r_kernel}.x-k3 ${r_short_desc}"
	device="bbai64" ; compress_snapshot_image

	r_board="BeaglePlay"
	unset r_board_adv
	r_processor="TI AM62"
	r_devices="beagle-am62"

	r_name="v${r_kernel}.x-k3 ${r_short_desc}"
	device="beagleplay" ; compress_snapshot_image

	r_board="PocketBeagle 2"
	r_board_adv=" (and PocketBeagle 2 Industrial)"
	r_processor="TI AM62"
	r_devices="pocketbeagle2-am62"

	r_name="v${r_kernel}.x-k3 ${r_short_desc}"
	device="pocketbeagle2" ; compress_snapshot_image

	#r_name="v${r_kernel}.x-k3 ${r_short_desc} (TechLab Workshop)"
	#device="pocketbeagle2-workshop" ; compress_snapshot_image

	rm -rf ${tempdir} || true
	cd ../
else
	echo "failure"
	exit 2
fi
#
