#!/bin/bash

source /tmp/overlay/mechaship/scripts/common.sh

case "${MECHASHIP_INFERENCE_BACKEND}" in
	rknn)
		model=yolov8.rknn
		apt_install python3-dev python3-pip gcc python3-opencv python3-numpy

		cp -a "${MECHASHIP_OVERLAY}/files/rknn-toolkit2/rknn_toolkit_lite2-2.3.0-cp312-cp312-manylinux_2_17_aarch64.manylinux2014_aarch64.whl" "/home/${MECHASHIP_USER}/temp/"
		cp -a "${MECHASHIP_OVERLAY}/files/rknn-toolkit2/librknnrt.so" "/home/${MECHASHIP_USER}/temp/"
		chown "${MECHASHIP_USER}:${MECHASHIP_USER}" "/home/${MECHASHIP_USER}/temp/"*

		run_as_mechaship_user "pip3 install ~/temp/rknn_toolkit_lite2-2.3.0-cp312-cp312-manylinux_2_17_aarch64.manylinux2014_aarch64.whl"
		install -m 0644 "/home/${MECHASHIP_USER}/temp/librknnrt.so" /usr/lib/librknnrt.so
		;;
	ncnn)
		model=yolov8n-416.ncnn.param
		apt_install python3-numpy python3-portalocker python3-requests python3-tqdm
		run_as_mechaship_user "python3 -m pip install --user --only-binary=:all: ncnn==1.0.20261020"
		run_as_mechaship_user "python3 -c 'import ncnn; ncnn.Net()'"
		;;
	*)
		echo "Unknown inference backend: ${MECHASHIP_INFERENCE_BACKEND}" >&2
		exit 1
		;;
esac

install -d -m 0755 /etc/mechaship
cat > /etc/mechaship/yolov8.yaml <<EOF
/detect_node:
  ros__parameters:
    backend: "${MECHASHIP_INFERENCE_BACKEND}"
    model_path: "${model}"
EOF
