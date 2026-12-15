#!/bin/bash

# Shared helpers for ci/daily-*.sh, sourced with: source "$(dirname "$0")/common.sh"

after_sdcard () {
	mv ./*.img ../
	cp -v ./syft.spdx.json.xz ../ || true
	cp -v ./syft.cdx.json.xz ../ || true
}

# xz_with_progress <file> [interval_seconds]
#   Same as 'xz -T0 -z <file>', but prints progress every interval (default 30s).
xz_with_progress () {
	local file="$1"
	local interval="${2:-30}"
	local - ; set -o pipefail

	pv -n -i "${interval}" "${file}" \
		2> >(while read -r pct ; do echo "  xz: ${pct}% ${file}" ; done) \
		| xz -T0 -z -c > "${file}.xz"
	local rc=$?

	if [ ${rc} -eq 0 ] ; then
		rm -f "${file}"
	else
		rm -f "${file}.xz"
	fi
	return ${rc}
}

compress_snapshot_image () {
	yml_file="${device}-${export_filename}-${filesize}.img.xz.yml.txt"
	sudo -uvoodoo mkdir -p /mnt/mirror/rcn-ee.us/rootfs/${rootfs}/${time}/
	sync

	echo "- name: ${r_board} ${debian_short} ${r_name} ${time}" >> ${yml_file}
	if [ -z "$r_kernel" ]; then
		#vendor (ti) kernels: no r_kernel
		echo "  description: ${debian_long} with ${r_description} for ${r_board} based on ${r_processor} processor" >> ${yml_file}
	elif [ -n "$r_support_date" ]; then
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
		echo "  spdx-json: https://raw.githubusercontent.com/beagleboard/beagle-spdx-json-2026/refs/heads/main/${time}/${device}-${export_filename}-${filesize}.syft.spdx.json.xz" >> ${yml_file}
	fi
	if [ -f ./syft.cdx.json.xz ] ; then
		echo "  cyclonedx-json: https://raw.githubusercontent.com/beagleboard/beagle-cdx-json-2026/refs/heads/main/${time}/${device}-${export_filename}-${filesize}.syft.cdx.json.xz" >> ${yml_file}
	fi

	extract_size=$(du -b ./${device}-${export_filename}-${filesize}.img | awk '{print $1}')
	echo "  extract_size: ${extract_size}" >> ${yml_file}
	extract_sha256=$(sha256sum ./${device}-${export_filename}-${filesize}.img | awk '{print $1}')
	echo "  extract_sha256: ${extract_sha256}" >> ${yml_file}

	echo "Creating... ${device}-${export_filename}-${filesize}.bmap"
	bmaptool -d create -o ./${device}-${export_filename}-${filesize}.bmap ./${device}-${export_filename}-${filesize}.img

	echo "Compressing... ${device}-${export_filename}-${filesize}.img"
	xz_with_progress ${device}-${export_filename}-${filesize}.img 30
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

# ci_build_rootfs [--tar]
#   --tar: keep the rootfs tarball (deploy/${export_filename}.tar)
ci_build_rootfs () {
	if [ -d ./deploy ] ; then
		sudo rm -rf ./deploy || true
	fi

	if [ "x$1" = "x--tar" ] ; then
		rm -f .notar
	else
		touch .notar
	fi
	touch .gitea.mirror
	echo "./RootStock-NG.sh -c ${config}"
	./RootStock-NG.sh -c ${config}

	source .project
}

# ci_setup_sdcard <board> <setup_sdcard.sh options...>
#   ci_setup_sdcard beagleplay --dtb beagleplay-swap
ci_setup_sdcard () {
	local board="$1" ; shift
	echo "sudo ./setup_sdcard.sh --img-${filesize} ${board}-${export_filename} $*"
	sudo ./setup_sdcard.sh --img-${filesize} ${board}-${export_filename} "$@"
	after_sdcard
}
