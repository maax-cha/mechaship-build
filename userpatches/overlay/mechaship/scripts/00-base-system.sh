#!/bin/bash

source /tmp/overlay/mechaship/scripts/common.sh

configure_local_mirror_hosts

if [[ -f /etc/apt/sources.list.d/extra-ppas.list ]]; then
	sed -i 's|http://ppa.launchpad.net|http://krr.ppa.launchpad.net|g' /etc/apt/sources.list.d/extra-ppas.list
fi

use_internal_apt_mirrors

apt_update
apt-get -y upgrade

locale-gen en_US.UTF-8
update-locale LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
