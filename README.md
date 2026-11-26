<h3 align="center">
  <a href=#><img src="https://raw.githubusercontent.com/armbian/.github/master/profile/logosmall.png" alt="Armbian logo"></a>
  <br><br>
</h3>

## MechaShip 이미지

`v26.08-mechaship`은 upstream Armbian `v26.08`에서 시작합니다. Ubuntu 24.04 Noble CLI에 ROS 2 Jazzy, micro-ROS Agent, MechaShip 워크스페이스와 MCU 서비스를 포함합니다. 기존 Rock 배포 이미지는 `v24.11-mechaship`에서 재빌드합니다. [Armbian 기준 커밋](https://github.com/armbian/build/commit/23ca24aec803e0bb17607f75bbb0516f151277a5)

| Flavor | 보드 | Armbian 설정 | 실기기 상태 |
|:--|:--|:--|:--|
| `v27.01b` | Raspberry Pi 5 8GB | `rpi4b / legacy` (Linux 6.12.103) | C920 실기 검증 |
| `v26.01b`, `v26.06a` | Rock 5A | `rock-5a / vendor` | **테스트 필요** |
| `v26.09b` | Rock 5C | `rock-5c / vendor` | **테스트 필요** |

빌드 호스트는 Debian 13 계열 또는 Docker가 가능한 Linux를 사용합니다. Pi 5 이미지는 다음과 같이 빌드합니다.

```bash
MECHASHIP_VARIANT=v27.01b ./tools/build-image.sh COMPRESS_OUTPUTIMAGE=img,sha
```

이미지와 SHA-256 체크섬은 `output/images/`에 생성됩니다. 래퍼는 `MECHASHIP_VARIANT`를 생략하면 기존과 같이 `v26.01b`를 선택합니다. Pi 5는 내장 Wi-Fi 인터페이스 `wlan0`에 `mechaship` 연결 프로필을 사용합니다. 주변기기 규칙은 `v26.09b`의 USB 식별자를 기준으로 하며 카메라 규칙은 USB 비디오 장치에 적용합니다. Pi 빌드는 NCNN 런타임을 설치합니다. 현재 고정한 MechaShip 커밋의 `mechaship_yolov8`은 RKNN만 지원하므로 Pi 빌드에서 제외합니다.

`v27.01b`는 Armbian 안정판 APT에서 미리 빌드한 legacy 커널과 DTB를 설치합니다. 두 패키지의 버전을 `26.8.3`으로 고정합니다. [Armbian 패키지 목록](https://docs.armbian.com/status/package-repository/)

MechaShip은 GPIO 헤더의 5 V 전원 핀으로 5 V에서 5 A 이상을 공급할 수 있는 전원을 사용합니다. `v27.01b`는 Pi 5에서 `usb_max_current_enable=1`로 USB 전류 한도를 높입니다. [Raspberry Pi 전원 문서](https://www.raspberrypi.com/documentation/computers/raspberry-pi.html#typical-power-requirements)

Pi 5의 GPIO2(물리 핀 3)는 온보드 팬과 같은 온도 기준과 듀티 단계를 사용합니다. GPIO2는 약 24 kHz의 소프트웨어 PWM을 출력합니다. 이 설정은 40핀 헤더의 I²C를 끕니다. 팬에는 별도 전원과 3.3 V 신호에 맞는 입력 회로를 사용합니다.

### Pi 5 실기기 검증

1. 테스트 이미지를 16GB 이상 microSD에 기록하고 부팅합니다. 3.3V USB–TTL 어댑터의 RX를 물리 핀 8(GPIO14/TX)에, TX를 핀 10(GPIO15/RX)에, GND를 핀 6에 연결합니다. 터미널을 115200 8N1, 흐름 제어 없음으로 열고 커널 로그와 로그인 프롬프트를 확인합니다. EEPROM 로그가 필요하면 별도 3핀 디버그 헤더를 사용합니다.
2. 테스트 계정 `ubuntu`의 초기 암호는 `ubuntu`입니다. 첫 로그인에서 암호를 변경하고 `cat /proc/cmdline`, `systemctl status serial-getty@ttyAMA0.service`, `zgrep '^CONFIG_USB_ACM=' /proc/config.gz`로 부트 설정과 ACM 모듈 구성을 확인합니다.
3. 실제 주변기기를 연결해 `/dev/ttyUROS`, `/dev/ttyMCU`, `/dev/ttyGPS`, `/dev/ttyLiDAR`, `/dev/ttyIMU`, `/dev/videoRGBCAMERA0`의 대상과 USB 속성을 `udevadm info`로 확인합니다. `ros2 launch mechaship_bringup mechaship_bringup.launch.py`로 카메라 영상과 센서 토픽을 확인합니다. 재부팅 후 콘솔 로그인과 장치 인식을 다시 확인합니다.
4. 온보드 팬을 연결합니다. 부하가 올라갈 때 온보드 팬 속도와 GPIO2의 주파수 및 듀티를 함께 측정합니다.

테스트 Pi 5에서 재부팅 후 `vcgencmd get_config usb_max_current_enable`은 `1`을 반환했습니다. TG15를 같은 허브 포트에 다시 연결한 뒤 C920은 약 47초 동안 30 fps를 유지했습니다. Pi 5는 LiDAR, GPS, IMU, MCU를 인식했습니다. 과전류 카운터는 0이었습니다.

실기기 검증을 통과한 동일 이미지와 SHA-256을 배포합니다. Rock 5A와 5C는 각 보드의 실기기 검증 후 상태를 갱신합니다.

## Purpose of This Repository

The **Armbian Linux Build Framework** creates customizable OS images based on **Debian** or **Ubuntu** for **single-board computers (SBCs)** and embedded devices.

It builds a complete Linux system including kernel, bootloader, and root filesystem, giving you control over versions, configuration, firmware, device trees, and system optimizations.

The framework supports **native**, **cross**, and **containerized** builds for multiple architectures (`x86_64`, `aarch64`, `armhf`, `riscv64`) and is suitable for development, testing, production, or automation.

> **Looking for prebuilt images?** Use [Armbian Imager](https://github.com/armbian/imager/releases) — the easiest way to download and flash Armbian to your SD card or USB drive. Available for Linux, macOS, and Windows.

## Quick Start

```bash
git clone https://github.com/armbian/build
cd build
./compile.sh
```

<a href="#how-to-build-an-image-or-a-kernel"><img src=".github/README.gif" alt="Build demonstration" width="100%"></a>

## Build Host Requirements

### Hardware
- **RAM:** ≥8GB (less with `KERNEL_BTF=no`)
- **Disk:** ~50GB free space
- **Architecture:** x86_64, aarch64, or riscv64

### Operating System
- **Native builds:** Armbian or Ubuntu 24.04 (Noble)
- **Containerized:** Any Docker-capable Linux
- **Windows:** WSL2 with Armbian/Ubuntu 24.04

### Software
- Superuser privileges (`sudo` or root)
- Up-to-date system (outdated Docker or other tools can cause failures)

## Resources

- **[Documentation](https://docs.armbian.com/Developer-Guide_Overview/)** — Comprehensive guides for building, configuring, and customizing
- **[Website](https://www.armbian.com)** — News, features, and board information
- **[Blog](https://blog.armbian.com)** — Development updates and technical articles
- **[Forums](https://forum.armbian.com)** — Community support and discussions

## Contributing

We welcome contributions! See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines on reporting issues, submitting changes, and contributing code.

## Support

### Community Forums
Get help from users and contributors on troubleshooting, configuration, and development.
👉 [forum.armbian.com](https://forum.armbian.com)

### Real-time Chat
Join discussions with developers and community members on IRC or Discord.
👉 [Community Chat](https://docs.armbian.com/Community_IRC/)

### Paid Consultation
For commercial projects, guaranteed response times, or advanced needs, paid support is available from Armbian maintainers.
👉 [Contact us](https://www.armbian.com/contact)

## Contributors

Thank you to everyone who has contributed to Armbian!

<a href="https://github.com/armbian/build/graphs/contributors">
  <img alt="Contributors" src="https://contrib.rocks/image?repo=armbian/build" />
</a>

## Armbian Partners

Our [partnership program](https://forum.armbian.com/subscriptions) supports Armbian's development and community. Learn more about [our Partners](https://armbian.com/partners).
