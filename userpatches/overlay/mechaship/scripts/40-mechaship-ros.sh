#!/bin/bash

source /tmp/overlay/mechaship/scripts/common.sh

install -D -m 0644 \
	"${MECHASHIP_OVERLAY}/files/udev/${MECHASHIP_UDEV_RULE}" \
	"/etc/udev/rules.d/${MECHASHIP_UDEV_RULE}"

apt_install \
	ros-jazzy-cv-bridge \
	ros-jazzy-robot-localization \
	ros-jazzy-sdformat-urdf \
	ros-jazzy-slam-toolbox \
	ros-jazzy-ublox-gps \
	ros-jazzy-usb-cam \
	ros-jazzy-vision-msgs

ignore_rknn_package=''
# The current detector requires RKNN.
if [[ "${MECHASHIP_INFERENCE_BACKEND}" != rknn ]]; then
	ignore_rknn_package='touch ~/ros2_ws/src/mechaship/mechaship_yolov8/COLCON_IGNORE'
fi

run_as_mechaship_user "
set -e
source /opt/ros/jazzy/setup.bash
source ~/ros2_ws/install/setup.bash
source ~/uros_ws/install/local_setup.bash
rm -rf ~/YDLidar-SDK
git clone https://github.com/YDLIDAR/YDLidar-SDK ~/YDLidar-SDK
cd ~/YDLidar-SDK
git checkout --detach e008f32ed7477c6351b49e2215f8fc5a797b8959
mkdir -p build
cd build
cmake ..
make -j${MECHASHIP_BUILD_JOBS}
sudo make install
rm -rf ~/ros2_ws/src/mechaship
git clone --no-checkout --single-branch -b '${MECHASHIP_REPO_BRANCH}' https://github.com/mechasolution/mechaship.git ~/ros2_ws/src/mechaship
cd ~/ros2_ws/src/mechaship
git checkout -B '${MECHASHIP_REPO_BRANCH}' '${MECHASHIP_REPO_COMMIT}'
git submodule update --init --recursive --depth=1
${ignore_rknn_package}
cd ~/ros2_ws
rosdep install --from-paths src --ignore-src -y \
	--skip-keys=micro_ros_agent \
	--skip-keys=ros_wit_imu_node
CMAKE_BUILD_PARALLEL_LEVEL=${MECHASHIP_BUILD_JOBS} \
	MAKEFLAGS=-j${MECHASHIP_BUILD_JOBS} \
	colcon build --symlink-install --executor sequential
"
