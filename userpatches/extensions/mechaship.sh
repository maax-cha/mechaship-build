#!/usr/bin/env bash

function user_config__mechaship() {
	if [[ "${BOARD}:${BRANCH}:${RELEASE}" != "${MECHASHIP_BOARD}:${MECHASHIP_BRANCH}:noble" ]]; then
		exit_with_error "MechaShip flavor ${MECHASHIP_VARIANT} requires ${MECHASHIP_BOARD}/${MECHASHIP_BRANCH}/noble" "Got ${BOARD}/${BRANCH}/${RELEASE}"
	fi
	TZDATA="Asia/Seoul"
	remove_packages armbian-config
}

function pre_customize_image__mechaship_variant() {
	# This file belongs to the build's rootfs, so parallel builds have separate selections.
	mkdir -p "${SDCARD}/tmp"
	printf '%s\n' "${MECHASHIP_VARIANT}" > "${SDCARD}/tmp/mechaship-variant"
}

function extension_prepare_config__mechaship_packages() {
	add_packages_to_image adduser build-essential ca-certificates cmake curl git gnupg \
		iw libcap2-bin locales lsb-release neofetch net-tools network-manager \
		openssh-server python3-pip python3-venv socat software-properties-common sudo
}
