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

compress_snapshot_image () {
	yml_file="${device}-${export_filename}-${filesize}.img.xz.yml.txt"
	sudo -uvoodoo mkdir -p /mnt/mirror/rcn-ee.us/rootfs/${rootfs}/${time}/
	sync

	echo "- name: ${r_board} ${debian_short} ${r_name} ${time}" >> ${yml_file}
	if [ -n "$r_support_date" ]; then
		echo "  description: ${debian_long} with ${r_description} for ${r_board}${r_board_adv} based on ${r_processor} processor running linux ${r_kernel}, mainline support till ${r_support_date}." >> "${yml_file}"
	else
		echo "  description: ${debian_long} with ${r_description} for ${r_board}${r_board_adv} based on ${r_processor} processor running linux ${r_kernel}." >> "${yml_file}"
	fi
	echo "  icon: https://media.githubusercontent.com/media/beagleboard/bb-imager-rs/refs/heads/main/assets/os/debian.png" >> ${yml_file}
	echo "  url: https://files.beagle.cc/file/beagleboard-public-2021/images/${device}-${export_filename}-${filesize}.img.xz" >> ${yml_file}
	echo "  bmap: https://raw.githubusercontent.com/beagleboard/distros/refs/heads/main/bmap-temp/${device}-${export_filename}-${filesize}.bmap" >> ${yml_file}
	if [ -f ./syft.spdx.json.xz ] ; then
		#Legacy
		echo "  sbom: https://raw.githubusercontent.com/beagleboard/sbom-archive/refs/heads/main/sbom/${device}-${export_filename}-${filesize}.syft.spdx.json.xz" >> ${yml_file}
		#Future
		echo "  spdx-json: https://raw.githubusercontent.com/beagleboard/sbom-archive/refs/heads/main/sbom/${device}-${export_filename}-${filesize}.syft.spdx.json.xz" >> ${yml_file}
	fi
	if [ -f ./syft.cdx.json.xz ] ; then
		echo "  cyclonedx-json: https://raw.githubusercontent.com/beagleboard/sbom-archive/refs/heads/main/sbom/${device}-${export_filename}-${filesize}.syft.cdx.json.xz" >> ${yml_file}
	fi

	extract_size=$(du -b ./${device}-${export_filename}-${filesize}.img | awk '{print $1}')
	echo "  extract_size: ${extract_size}" >> ${yml_file}
	extract_sha256=$(sha256sum ./${device}-${export_filename}-${filesize}.img | awk '{print $1}')
	echo "  extract_sha256: ${extract_sha256}" >> ${yml_file}

	echo "Creating... ${device}-${export_filename}-${filesize}.bmap"
	bmaptool -d create -o ./${device}-${export_filename}-${filesize}.bmap ./${device}-${export_filename}-${filesize}.img

	echo "Compressing... ${device}-${export_filename}-${filesize}.img"
	xz -T0 -z ${device}-${export_filename}-${filesize}.img
	sync

	image_download_size=$(du -b ./${device}-${export_filename}-${filesize}.img.xz | awk '{print $1}')
	echo "  image_download_size: ${image_download_size}" >> ${yml_file}
	image_download_sha256=$(sha256sum ./${device}-${export_filename}-${filesize}.img.xz | awk '{print $1}')
	echo "  image_download_sha256: ${image_download_sha256}" >> ${yml_file}

	echo "  release_date: '${time}'" >> ${yml_file}
	echo "  init_format: sysconf" >> ${yml_file}
	echo "  devices:" >> ${yml_file}
	echo "    - ${r_devices}" >> ${yml_file}
	echo "    - recommended" >> ${yml_file}

	sync

	sha256sum ${device}-${export_filename}-${filesize}.img.xz > ${device}-${export_filename}-${filesize}.img.xz.sha256sum
	sudo -uvoodoo cp -v ./${device}-${export_filename}-${filesize}.bmap /mnt/mirror/rcn-ee.us/rootfs/${rootfs}/${time}/
	sudo -uvoodoo cp -v ./${device}-${export_filename}-${filesize}.img.xz /mnt/mirror/rcn-ee.us/rootfs/${rootfs}/${time}/
	sudo -uvoodoo cp -v ./${device}-${export_filename}-${filesize}.img.xz.sha256sum /mnt/mirror/rcn-ee.us/rootfs/${rootfs}/${time}/
	sudo -uvoodoo cp -v ./${device}-${export_filename}-${filesize}.img.xz.yml.txt /mnt/mirror/rcn-ee.us/rootfs/${rootfs}/${time}/
	sudo -uvoodoo cp -v ./syft.spdx.json.xz /mnt/mirror/rcn-ee.us/rootfs/${rootfs}/${time}/${device}-${export_filename}-${filesize}.syft.spdx.json.xz || true
	sudo -uvoodoo cp -v ./syft.cdx.json.xz /mnt/mirror/rcn-ee.us/rootfs/${rootfs}/${time}/${device}-${export_filename}-${filesize}.syft.cdx.json.xz || true
}

after_sdcard () {
	mv ./*.img ../
	cp -v ./syft.spdx.json.xz ../ || true
	cp -v ./syft.cdx.json.xz ../ || true
}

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
