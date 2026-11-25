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
