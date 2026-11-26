#!/bin/bash

source /tmp/overlay/mechaship/scripts/common.sh

if ! id "${MECHASHIP_USER}" >/dev/null 2>&1; then
	adduser --gecos "${MECHASHIP_REALNAME},,," --disabled-password --shell /bin/bash "${MECHASHIP_USER}"
fi

echo "${MECHASHIP_USER}:${MECHASHIP_PASSWORD}" | chpasswd

for group in sudo dialout video render input gpio i2c spi; do
	getent group "${group}" >/dev/null || groupadd --system "${group}"
	usermod -aG "${group}" "${MECHASHIP_USER}"
done

install -d -m 0755 /etc/sudoers.d
cat > "/etc/sudoers.d/90-${MECHASHIP_USER}-nopasswd" <<EOF
${MECHASHIP_USER} ALL=(ALL) NOPASSWD: ALL
EOF
chmod 0440 "/etc/sudoers.d/90-${MECHASHIP_USER}-nopasswd"

install -d -o "${MECHASHIP_USER}" -g "${MECHASHIP_USER}" "/home/${MECHASHIP_USER}/temp"

install_file 0755 "${MECHASHIP_OVERLAY}/files/bin/mechaship-clear-console" /usr/local/sbin/mechaship-clear-console

install_file 0644 "${MECHASHIP_OVERLAY}/files/systemd/getty@tty1.service.d/10-mechaship-clear.conf" /etc/systemd/system/getty@tty1.service.d/10-mechaship-clear.conf

if [[ -n "${MECHASHIP_NETPLAN_FILE:-}" ]]; then
	wifi_profile="/etc/netplan/90-mechaship-wifi.yaml"
	install_file 0600 "${MECHASHIP_OVERLAY}/files/netplan/${MECHASHIP_NETPLAN_FILE}" "${wifi_profile}"
	sed -i "s/@WIFI_INTERFACE@/${MECHASHIP_WIFI_INTERFACE}/" "${wifi_profile}"
fi

if [[ -d /etc/cloud/cloud.cfg.d ]]; then
	install_file 0644 "${MECHASHIP_OVERLAY}/files/cloud/91-disable-default-user.cfg" /etc/cloud/cloud.cfg.d/91-disable-default-user.cfg
fi

rm -f /root/.not_logged_in_yet

install_file 0644 "${MECHASHIP_OVERLAY}/files/ssh/90-mechaship-password-auth.conf" /etc/ssh/sshd_config.d/90-mechaship-password-auth.conf

echo "${MECHASHIP_HOSTNAME_PREFIX}" > /etc/hostname.tpl
chmod 0644 /etc/hostname.tpl

install_file 0755 "${MECHASHIP_OVERLAY}/files/bin/mechaship-firstboot-hostname" /usr/local/sbin/mechaship-firstboot-hostname

install_file 0644 "${MECHASHIP_OVERLAY}/files/systemd/mechaship-firstboot-hostname.service" /etc/systemd/system/mechaship-firstboot-hostname.service

systemctl enable mechaship-firstboot-hostname.service

if [[ -x /usr/bin/ping ]]; then
	setcap cap_net_raw+ep /usr/bin/ping || true
fi

# Install the MOTD links after Armbian disables the initial login banner.
apt_install landscape-common update-notifier-common ubuntu-pro-client

install_file 0644 "${MECHASHIP_OVERLAY}/files/ssh/91-mechaship-motd.conf" /etc/ssh/sshd_config.d/91-mechaship-motd.conf

ensure_line "session    optional     pam_motd.so  motd=/run/motd.dynamic" /etc/pam.d/sshd
ensure_line "session    optional     pam_motd.so noupdate" /etc/pam.d/sshd

install_file 0755 "${MECHASHIP_OVERLAY}/files/motd/00-mechaship-banner" /etc/update-motd.d/00-mechaship-banner

if [[ -d /etc/update-motd.d ]]; then
	chmod +x /etc/update-motd.d/00-header 2>/dev/null || true
	chmod +x /etc/update-motd.d/10-help-text 2>/dev/null || true
	chmod +x /etc/update-motd.d/50-landscape-sysinfo 2>/dev/null || true
	chmod +x /etc/update-motd.d/90-updates-available 2>/dev/null || true
	chmod +x /etc/update-motd.d/91-release-upgrade 2>/dev/null || true
	chmod +x /etc/update-motd.d/91-contract-ua-esm-status 2>/dev/null || true
	chmod +x /etc/update-motd.d/92-unattended-upgrades 2>/dev/null || true
	chmod +x /etc/update-motd.d/95-hwe-eol 2>/dev/null || true
	chmod +x /etc/update-motd.d/98-fsck-at-reboot 2>/dev/null || true
	chmod +x /etc/update-motd.d/98-reboot-required 2>/dev/null || true
fi
