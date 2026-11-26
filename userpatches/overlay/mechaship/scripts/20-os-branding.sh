#!/bin/bash

source /tmp/overlay/mechaship/scripts/common.sh

set_os_release_value() {
	local key="$1"
	local value="$2"
	local file="/etc/os-release"

	if grep -q "^${key}=" "${file}"; then
		sed -i "s|^${key}=.*|${key}=${value}|" "${file}"
	else
		echo "${key}=${value}" >> "${file}"
	fi
}

source /etc/os-release
set_os_release_value PRETTY_NAME "\"MechaShip OS with ${NAME} ${VERSION%% (*}\""
set_os_release_value HOME_URL '"https://bluexrobotics.kr"'
set_os_release_value SUPPORT_URL '"https://forums.bluexrobotics.kr"'
set_os_release_value BUG_REPORT_URL '"https://bluexrobotics.kr/bugs"'
set_os_release_value PRIVACY_POLICY_URL '"https://bluexrobotics.kr"'
