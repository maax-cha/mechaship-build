#!/usr/bin/env bash

function extension_prepare_config__mechaship_rock5() {
	add_packages_to_image gdisk parted
}

function pre_customize_image__mechaship_rock5_tools() {
	local files="${USERPATCHES_PATH}/overlay/mechaship/files"
	install -D -m 0755 "${files}/bin/mechaship-rock5c-selftest" "${SDCARD}/usr/local/bin/mechaship-rock5c-selftest"
	if [[ "${IMAGE_PARTITION_TABLE}" == gpt ]]; then
		install -D -m 0755 "${files}/bin/mechaship-repair-gpt" "${SDCARD}/usr/local/sbin/mechaship-repair-gpt"
		install -D -m 0644 "${files}/systemd/mechaship-repair-gpt.service" "${SDCARD}/etc/systemd/system/mechaship-repair-gpt.service"
		chroot_sdcard systemctl enable mechaship-repair-gpt.service
	fi
}

function image_specific_armbian_env_ready__mechaship_rock5_fan() {
	local boot="${SDCARD}/boot"
	local name="mechaship-${BOARD}-fan"
	local env_file="${boot}/armbianEnv.txt"
	local overlay="${boot}/overlay-user/${name}.dtbo"
	mkdir -p "${boot}/overlay-user"
	dtc -@ -I dts -O dtb -o "${overlay}" "${EXTENSION_DIR}/${BOARD}-fan.dts"
	fdtoverlay -i "${boot}/dtb/${BOOT_FDT_FILE}" -o /dev/null "${overlay}"

	local overlays
	overlays="$(sed -n 's/^user_overlays=//p' "${env_file}")"
	if [[ " ${overlays} " != *" ${name} "* ]]; then
		sed -i '/^user_overlays=/d' "${env_file}"
		printf 'user_overlays=%s\n' "${overlays:+${overlays} }${name}" >> "${env_file}"
	fi
}
