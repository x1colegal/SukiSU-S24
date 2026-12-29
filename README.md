# SukiSU S24

Custom EZIF kernel and matching SukiSU Nova Manager for **Samsung Galaxy S24 Exynos (SM-S921B / e1s)**, maintained by x1colegal.

## Features

- SukiSU Nova with UAPI 7 userspace and SUSFS.
- BBRv1 as default TCP congestion control.
- ZSTD as actual default ZRAM compressor.
- Legacy Netfilter IPv6 NAT support; nftables disabled.
- ARM64 Manager with Miuix and matching signing certificate.
- AnyKernel3 installation package and SHA-256 checksums.

Build #81 booted on the maintainer's SM-S921B with BBR and ZSTD confirmed at runtime. Other firmware revisions and features are not independently certified.

## Downloads

Get the matching kernel and Manager from [GitHub Releases](https://github.com/x1colegal/SukiSU-S24/releases). The v1.0 release uses [Build #81](https://github.com/x1colegal/SukiSU-S24/actions/runs/52434087708).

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

Based on [dx4m's Samsung kernel](https://github.com/dx4m/android-kernel-samsung-e1s), [SukiSU Nova](https://github.com/SukiSU-Nova/SukiSU-Nova), [SUSFS](https://gitlab.com/simonpunk/susfs4ksu) and [dx4m's build scripts](https://github.com/dx4m/kernel-buildscript-e1s). Original licenses and copyright notices apply. Independent project, not affiliated with Samsung or upstream SukiSU Nova.
