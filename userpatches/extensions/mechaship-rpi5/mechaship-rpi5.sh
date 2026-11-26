#!/usr/bin/env bash

MECHASHIP_RPI5_APT_VERSION="26.8.3"
MECHASHIP_RPI5_KERNEL_VERSION="6.12.103"

function user_config__mechaship_rpi5_kernel() {
	KERNELSOURCE=none
	BETA=no
}

function post_install_kernel_debs__mechaship_rpi5_kernel() {
	local repo="${SDCARD}/etc/apt/sources.list.d/armbian.sources"
	local kernel_package="linux-image-${BRANCH}-bcm2711"
	local dtb_package="linux-dtb-${BRANCH}-bcm2711"
	local abi="${MECHASHIP_RPI5_KERNEL_VERSION}-${BRANCH}-bcm2711"

	mv "${repo}.disabled" "${repo}"
	do_with_retries 3 chroot_sdcard_apt_get_update
	chroot_sdcard_apt_get_install "${kernel_package}=${MECHASHIP_RPI5_APT_VERSION}" "${dtb_package}=${MECHASHIP_RPI5_APT_VERSION}"
	chroot_sdcard apt-mark hold "${kernel_package}" "${dtb_package}"
	mv "${repo}" "${repo}.disabled"

	if [[ ! -s "${SDCARD}/boot/vmlinuz-${abi}" ||
		! -s "${SDCARD}/usr/lib/linux-image-${abi}/broadcom/bcm2712-rpi-5-b.dtb" ||
		! -s "${SDCARD}/usr/lib/linux-image-${abi}/overlays/uart0-pi5.dtbo" ]]; then
		exit_with_error "Unexpected Armbian Pi 5 kernel or DTB" "${abi}"
	fi

	IMAGE_INSTALLED_KERNEL_VERSION="${MECHASHIP_RPI5_KERNEL_VERSION}"
}

function pre_update_initramfs__mechaship_rpi5_initramfs() {
	update_initramfs "${MOUNT}"
}

function pre_umount_final_image__900_mechaship_rpi5_boot() {
	# Run after bcm2711 writes the boot files.
	local firmware="${MOUNT}/boot/firmware"
	local cmdline="${firmware}/cmdline.txt"
	local overlay="${MOUNT}/usr/local/share/mechaship/mechaship-gpio2-fan.dtbo"
	local hook="zzzz-mechaship-fan-overlay"
	local original_cmdline
	original_cmdline="$(cat "${cmdline}")"
	if [[ ! -s "${firmware}/config.txt" || ! -s "${firmware}/overlays/uart0-pi5.dtbo" ||
		"${original_cmdline}" == *$'\n'* ||
		! "${original_cmdline}" =~ (^|[[:blank:]])console=serial0,115200[[:blank:]]+console=tty1([[:blank:]]|$) ||
		! "${original_cmdline}" =~ (^|[[:blank:]])loglevel=1([[:blank:]]|$) ]]; then
		exit_with_error "Unexpected Raspberry Pi boot files" "${firmware}"
	fi

	mkdir -p "${overlay%/*}"
	dtc -@ -I dts -O dtb -o "${overlay}" "${EXTENSION_DIR}/mechaship-gpio2-fan.dts"
	cp "${overlay}" "${firmware}/overlays/"
	install -D -m 0755 "${EXTENSION_DIR}/${hook}" "${MOUNT}/etc/kernel/postinst.d/${hook}"
	mkdir -p "${MOUNT}/etc/kernel/postrm.d"
	ln -sfn "../postinst.d/${hook}" "${MOUNT}/etc/kernel/postrm.d/${hook}"

	cat >> "${firmware}/config.txt" <<-'EOF'

		[pi5]
		enable_uart=1
		usb_max_current_enable=1
		dtoverlay=uart0-pi5
		dtoverlay=mechaship-gpio2-fan

		[all]
	EOF
	sed -E -i \
		-e 's/(^|[[:blank:]])console=serial0,115200[[:blank:]]+console=tty1([[:blank:]]|$)/\1console=tty1 console=ttyAMA0,115200n8\2/' \
		-e 's/(^|[[:blank:]])loglevel=1([[:blank:]]|$)/\1loglevel=7\2/' \
		"${cmdline}"
	display_alert "Configured GPIO14/15 serial console" "ttyAMA0 at 115200 8N1" "info"
	display_alert "Configured GPIO2 fan PWM" "Pi 5" "info"
}
