# SukiSU S24

Custom Linux kernel and SukiSU Nova builds for the **Samsung Galaxy S24 Exynos (SM-S921B, device codename `e1s`)**.

This is an independent community project maintained by **x1colegal**. It is not affiliated with Samsung or the SukiSU Nova upstream project.

## Features

- Samsung EZIF kernel source and device-specific build configuration.
- SukiSU Nova integrated into the kernel.
- Matching ARM64 SukiSU Manager and `ksud`, targeting UAPI 7.
- SUSFS support.
- BBR configured as the default TCP congestion control algorithm.
- IPv6 NAT support through the legacy Netfilter/iptables stack.
- ZRAM support with ZSTD configured as the kernel default compressor.
- Miuix selected as the default interface in the Manager.
- AnyKernel3 installer package for recovery-based installation.
- Build diagnostics and SHA-256 checksums published with each build.

The Android/Samsung userspace may apply its own runtime settings. Kernel defaults do not guarantee that every setting remains selected after Android finishes booting.

## Downloads

Stable packages are published in [GitHub Releases](https://github.com/x1colegal/SukiSU-S24/releases).

Each release may include:

| File | Description |
| --- | --- |
| `AK3-Kernel.zip` | AnyKernel3 package for the SM-S921B EZIF kernel |
| `Manager.apk` | Matching ARM64 SukiSU Nova Manager |
 
Build logs, kernel configuration, module information and checksums are available from the corresponding [GitHub Actions run](https://github.com/x1colegal/SukiSU-S24/actions).

## Installation

1. Confirm that the device is **SM-S921B (e1s)** and is running firmware compatible with the EZIF kernel build.
2. Keep a known-good copy of the original boot-related images and a working recovery method.
3. Download `AK3-Kernel.zip` from the selected release.
4. Flash the ZIP using a compatible recovery and follow the installer's on-screen result.
5. Install the matching `Manager.apk` from the same release.
6. Reboot and verify that the device, root integration, connectivity and essential hardware functions work as expected.

Do not flash this package on other Galaxy S24 variants or unrelated devices. A successful build does not guarantee compatibility with a different firmware revision.

## Building

The dedicated EZIF workflow builds the kernel and matching Manager together:

- [Build SukiSU Nova for EZIF](https://github.com/x1colegal/SukiSU-S24/actions/workflows/build_ezif_sukisu.yml)
- [Build Manager](https://github.com/x1colegal/SukiSU-S24/actions/workflows/build_sukisu_manager.yml)

The workflow pins the Samsung kernel source revision and the SukiSU Nova Manager source revision, applies the project-specific build integration, verifies the Manager signing certificate, and uploads the resulting artifacts.

For local builds, the inherited build scripts are provided in this repository. Their generic options are not a substitute for the dedicated EZIF workflow configuration.

## Source and credits

- **Samsung kernel source:** [dx4m/android-kernel-samsung-e1s](https://github.com/dx4m/android-kernel-samsung-e1s)
- **SukiSU Nova:** [SukiSU-Nova/SukiSU-Nova](https://github.com/SukiSU-Nova/SukiSU-Nova)
- **SUSFS:** [simonpunk/susfs4ksu](https://gitlab.com/simonpunk/susfs4ksu)
- **Original build scripts:** [dx4m/kernel-buildscript-e1s](https://github.com/dx4m/kernel-buildscript-e1s)
- **Android kernel infrastructure:** [AOSP](https://android.googlesource.com/kernel/manifest/)

Samsung, Linux, SukiSU Nova, SUSFS and other third-party components retain their respective copyrights and licenses. See the repository license files and upstream notices for details.

## Disclaimer

This project is provided as-is, without warranty. Custom kernels, root modifications and recovery flashing can cause data loss, boot failures, reduced security, warranty or Knox implications, or loss of device functionality. You are responsible for checking compatibility, maintaining backups and deciding whether to install the software.

Report project-specific issues through [GitHub Issues](https://github.com/x1colegal/SukiSU-S24/issues). Include the exact release, firmware version and relevant logs.
