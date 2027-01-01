# SukiSU S24

Custom EZIF kernel and matching SukiSU Nova Manager for **Samsung Galaxy S24 Exynos (SM-S921B / e1s)**, maintained by x1colegal.

## Kernel additions and changes compared with the original Samsung EZIF configuration

- Integrated SukiSU Nova and SUSFS.
- Enabled BBR TCP congestion control and selected it as the default instead of CUBIC.
- Enabled NAT66 (IPv6 NAT and MASQUERADE) through legacy ip6tables/Netfilter.
- Changed the default ZRAM compressor from LZO-RLE to ZSTD, including the driver default.

These are changes made by this project, not a list of features assumed to be enabled in the original Samsung firmware.

## Manager and packaging

- ARM64 Manager with UAPI 7, Miuix and matching signing certificate.
- AnyKernel3 installation package and SHA-256 checksums.

Build #81 booted on the maintainer's SM-S921B with BBR and ZSTD confirmed at runtime. EZIF is the confirmed working firmware. Newer One UI 9.0 firmware versions may work, but compatibility has not been tested or confirmed. Keep a backup and a working recovery method.

## Downloads

Download [SukiSU-S24 v1.0](https://github.com/x1colegal/SukiSU-S24/releases/tag/v1.0) or browse [all releases](https://github.com/x1colegal/SukiSU-S24/releases/). The v1.0 release uses [Build #81](https://github.com/x1colegal/SukiSU-S24/actions/runs/52434087708).

| Asset | Description |
| --- | --- |
| AK3-Kernel.zip | Recovery-flashable kernel |
| Manager.apk | Matching signed ARM64 Manager |
| SHA256SUMS.txt | Integrity checks |

## Installation

1. Verify SM-S921B and compatible EZIF firmware.
2. Back up boot-related images and ensure recovery is available.
3. Flash AK3-Kernel.zip using compatible recovery.
4. Install the matching Manager.apk and reboot.

Do not flash on other models. Root and custom kernels may affect security, Knox, warranty and device functionality.

## Repositories

| Repository | Purpose |
| --- | --- |
| [SukiSU-S24](https://github.com/x1colegal/SukiSU-S24) | Build automation, packaging and releases |
| [SukiSU-S24-Kernel](https://github.com/x1colegal/SukiSU-S24-Kernel/tree/ezif) | Integrated EZIF kernel source |
| [SukiSU-S24-Manager](https://github.com/x1colegal/SukiSU-S24-Manager) | Manager and userspace source |

## Building

[EZIF workflow](https://github.com/x1colegal/SukiSU-S24/actions/workflows/build_ezif_sukisu.yml) checks out the integrated kernel and Manager repositories, builds and signs the Manager, binds the kernel to its certificate, compiles and packages the kernel, and publishes artifacts and diagnostics. Source changes belong in the corresponding source repository.

## Credits and licensing

Original Samsung EZIF source: [Samsung Open Source](https://opensource.samsung.com/) via [dx4m's exact EZIF commit](https://github.com/dx4m/android-kernel-samsung-e1s/commit/dbb1ce47f0ea615acb2a8e70555c5347206016c6).

Based on [dx4m's Samsung kernel](https://github.com/dx4m/android-kernel-samsung-e1s), [SukiSU Nova](https://github.com/SukiSU-Nova/SukiSU-Nova), [SUSFS](https://gitlab.com/simonpunk/susfs4ksu) and [dx4m's build scripts](https://github.com/dx4m/kernel-buildscript-e1s). Original licenses and copyright notices apply. Independent project, not affiliated with Samsung or upstream SukiSU Nova.
