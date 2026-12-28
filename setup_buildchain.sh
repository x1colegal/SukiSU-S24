#!/bin/bash

# SPDX-License-Identifier: GPL-3.0
#
# Kernel build script for Samsung S24 (Exynos)

CURRENT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BUILDCHAIN="${CURRENT_DIR}/buildchain"
KERNELBUILD="${CURRENT_DIR}/kernelbuild"

TOOLS="${KERNELBUILD}/tools"
PREBUILTS="${KERNELBUILD}/prebuilts"
EXTERNAL="${KERNELBUILD}/external"
BUILD="${KERNELBUILD}/build"

KERNEL_DIR="${KERNELBUILD}/common"

KERNELSU_BRANCH="ezif"

YELLOW='\033[1;33m'
NC='\033[0m' # No Color

ENABLE_RUNNER=false
CLEANUP_RUNNER=false
GETKSUVERSION=false
GETTAGVERSION=false
GETKERNELVERSION=false
SAMSUNG_PATCH_LEVEL=false
ENABLE_SUSFS=true
ENABLE_SUKI=true
ENABLE_KSU=false
ENABLE_KSU_NEXT=false
CLEAN_KERNEL=false
PRINTHELP=false
DISABLE_LKM=false
ENABLE_BBG=false
OTHER_ARGS=()

function getAOSPBuildtools() {
	echo "[💠] Getting the buildchain"
	mkdir "$BUILDCHAIN" && cd "$BUILDCHAIN"
	repo init --depth=1 -u https://android.googlesource.com/kernel/manifest -b common-android15-6.6
	repo sync
	cd "$CURRENT_DIR"
	echo "[✅] Done."
}

function getSamsungKernel() {
	echo "[💠] Getting Samsung kernel for S24 (Exynos) from github"
	cd "$KERNELBUILD"
	git clone https://github.com/x1colegal/SukiSU-S24-Kernel.git -b "$1" common
	cd "$CURRENT_DIR"
	echo "[✅] Done."
}

function getAnyKernel() {
	echo "[💠] Getting AnyKernel3 from github"
	cd "$KERNELBUILD"
	git clone https://github.com/dx4m/AnyKernel3-S921B.git -b e1s AK3
	cd "$CURRENT_DIR"
	echo "[✅] Done."
}

function movePrebuilts() {
	echo "[💠] Moving buildchain from AOSP Buildchain to ${KERNELBUILD} folder"
	mv "$BUILDCHAIN/tools" "$TOOLS"
	mv "$BUILDCHAIN/prebuilts" "$PREBUILTS"
	mv "$BUILDCHAIN/external" "$EXTERNAL"
	mv "$BUILDCHAIN/build" "$BUILD"
	echo "[✅] Done."
}

function copyPrebuilts() {
	echo "[💠] Copying buildchain from AOSP Buildchain to ${KERNELBUILD} folder"
	cp -r "$BUILDCHAIN/tools" "$TOOLS"
	cp -r "$BUILDCHAIN/prebuilts" "$PREBUILTS"
	cp -r "$BUILDCHAIN/external" "$EXTERNAL"
	cp -r "$BUILDCHAIN/build" "$BUILD"
	echo "[✅] Done."
}

function rmPrebuilts() {
	echo "[💠] Removing buildchain from ${KERNELBUILD} folder"
	rm -rf "$TOOLS" "$PREBUILTS" "$EXTERNAL" "$BUILD"
	echo "[✅] Done."
}

function removeAOSPBuildchain() {
	echo "[💠] Remove AOSP Buildchain"
	rm -rf "$BUILDCHAIN"
	echo "[✅] Done."
}

function getSukiSU() {
	echo "[💠] Getting SukiSU-Nova"
	cd "$KERNEL_DIR"
	curl -LSs "https://raw.githubusercontent.com/SukiSU-Nova/SukiSU-Nova/main/kernel/setup.sh" | bash -s builtin
	cd "$CURRENT_DIR"
	echo "[✅] Done."
}

function getKernelSU() {
	echo "[💠] Getting KernelSU"
	cd "$KERNEL_DIR"
	curl -LSs "https://raw.githubusercontent.com/tiann/KernelSU/main/kernel/setup.sh" | bash -s main

	if [ "$DISABLE_LKM" = false ]; then
		sed -i 's/#ifdef MODULE/#ifndef MODULE/g' KernelSU/kernel/supercall/dispatch.c
	fi

	cd "$CURRENT_DIR"
	echo "[✅] Done."
}

# The dev-susfs setup.sh clones pershoot's fork (the dev one clones upstream),
# so it is used for both branches.
function getKernelSUNext() {
	local branch="dev"
	[ "$ENABLE_SUSFS" = true ] && branch="dev-susfs"
	echo "[💠] Getting KernelSU-Next (${branch})"
	cd "$KERNEL_DIR"
	curl -LSs "https://raw.githubusercontent.com/pershoot/KernelSU-Next/refs/heads/dev-susfs/kernel/setup.sh" | bash -s "$branch"
	cd "$CURRENT_DIR"
	echo "[✅] Done."
}

function ksuDir() {
	local d
	for d in KernelSU KernelSU-Next; do
		[ -d "$KERNEL_DIR/$d" ] && echo "$KERNEL_DIR/$d" && return 0
	done
	return 1
}

# SUSFS is fully integrated in the pinned kernel source repository.
# This flag only controls the build configuration marker; never download or
# apply SUSFS patches during setup/build.
function verifyIntegratedSuSFS(){
	for file in fs/susfs.c include/linux/susfs.h include/linux/susfs_def.h; do
		test -s "$KERNEL_DIR/$file" || { echo "[❌] Missing integrated SUSFS source: $file"; exit 1; }
	done
	grep -q 'CONFIG_KSU_SUSFS' "$KERNEL_DIR/KernelSU/kernel/Kconfig" || exit 1
	echo "[✅] SUSFS source already integrated in kernel repository."
}

function getBBG(){
	echo "[💠] Getting Baseband-Guard"
	cd "$KERNEL_DIR"
	curl -LSs https://raw.githubusercontent.com/vc-teahouse/Baseband-guard/refs/heads/main/setup.sh | bash -s
	cd "$CURRENT_DIR"
	echo "[✅] Done."
}

function getEverything(){
	getSamsungKernel "$KERNELSU_BRANCH"
	[ -d "$KERNELBUILD/AK3" ] || getAnyKernel
	test -d "$KERNEL_DIR/KernelSU" || exit 1
	verifyIntegratedSuSFS
}

while [[ $# -gt 0 ]]; do
	case "$1" in
		--runner)
			ENABLE_RUNNER=true
			shift
			;;
		--cleanup)
			CLEANUP_RUNNER=true
			shift
			;;
		--getKSUVer)
			GETKSUVERSION=true
			shift
			;;
		--getTagVer)
			GETTAGVERSION=true
			shift
			;;
		--getKernelVer)
			GETKERNELVERSION=true
			shift
			;;
		--getSamsungPatchLevel)
			SAMSUNG_PATCH_LEVEL=true
			shift
			;;
		--enable-susfs)
			ENABLE_SUSFS=true
			shift
			;;
		--disable-susfs)
			ENABLE_SUSFS=false
			shift
			;;
		--enable-suki)
			ENABLE_SUKI=true
			ENABLE_KSU=false
			ENABLE_KSU_NEXT=false
			shift
			;;
		--disable-suki)
			ENABLE_SUKI=false
			shift
			;;
		--enable-ksu)
			ENABLE_KSU=true
			ENABLE_SUKI=false
			ENABLE_KSU_NEXT=false
			shift
			;;
		--disable-ksu)
			ENABLE_KSU=false
			shift
			;;
		--enable-ksu-next)
			ENABLE_KSU_NEXT=true
			ENABLE_SUKI=false
			ENABLE_KSU=false
			shift
			;;
		--disable-ksu-next)
			ENABLE_KSU_NEXT=false
			shift
			;;
		--disableFakeLKM)
			DISABLE_LKM=true
			shift
			;;
		--enable-bbg)
			ENABLE_BBG=true
			shift
			;;
		--disable-bbg)
			ENABLE_BBG=false
			shift
			;;
		--cleanKernel)
			CLEAN_KERNEL=true
			shift
			;;
		-b)
			shift
			KERNELSU_BRANCH="$1"
			shift
			;;
		--help)
			PRINTHELP=true
			shift
			;;
		*)
			OTHER_ARGS+=("$1")
			shift
			;;
	esac
done

if [ "$PRINTHELP" = true ]; then
	echo "setup_buildchain.sh [OPTIONS]"
	echo "OPTIONS:"
	printf "\t--runner (Uses runner mode, which Github Actions uses)\n"
	printf "\t--cleanup (Cleans from runner mode)\n"
	printf "\t--getKSUVer (Gets KernelSU version -- Github Actions)\n"
	printf "\t--getTagVer (Gets Tag version -- Github Actions)\n"
	printf "\t--getKernelVer (Gets current Kernel version -- Github Actions)\n"
	printf "\t--getSamsungPatchLevel (Gets current patchlevel -- Github Actions)\n"
	printf "\t--enable-susfs / --disable-susfs (Enable/disable SuSFS. Default enabled)\n"
	printf "\t--enable-suki / --disable-suki (Enable/disable SukiSU-Nova. Default disabled)\n"
	printf "\t--enable-ksu / --disable-ksu (Enable/disable KernelSU. Default enabled)\n"
	printf "\t--enable-ksu-next / --disable-ksu-next (Enable/disable KernelSU-Next. Branch dev-susfs with SuSFS, dev without. Default disabled)\n"
	printf "\t--disableFakeLKM (Disables fake LKM mode in KernelSU -- Since v3.0.0 GKI mode is deprecated)\n"
	printf "\t--enable-bbg / --disable-bbg (Enable/disable Baseband-Guard. Default disabled)\n"
	printf "\t--cleanKernel (Gets a clean Kernel from Github -- e.g. for resetup)\n"
	printf "\t-b [val] (Select different branch of the Samsung Kernel. Default main)\n"
	printf "\t--help (Prints this message)\n"
	printf "\n"
	printf "Default without any options: KernelSU + SuSFS, no Baseband-Guard\n"
	exit 0
fi

if [ "$SAMSUNG_PATCH_LEVEL" = true ]; then
	if [ ! -d "$KERNEL_DIR" ]; then
		exit 1
	fi
	cd "$KERNEL_DIR"
	echo "$(make sampatchlevel)"
	cd "$CURRENT_DIR"
	exit 0
fi

if [ "$GETKERNELVERSION" = true ]; then
	if [ ! -d "$KERNEL_DIR" ]; then
		exit 1
	fi
	cd "$KERNEL_DIR"
	echo "$(make kernelversion)-g$(git rev-parse --short HEAD)"
	cd "$CURRENT_DIR"
	exit 0
fi

if [ "$GETTAGVERSION" = true ]; then
	KSU_DIR="$(ksuDir)" || exit 1
	cd "$KSU_DIR"
	echo "$(git tag --sort=-v:refname | head -n1)-$(git rev-parse --short HEAD)"
	cd "$CURRENT_DIR"
	exit 0
fi

if [ "$GETKSUVERSION" = true ]; then
	KSU_DIR="$(ksuDir)" || exit 1
	cd "$KSU_DIR"
	echo "$(git tag --sort=-v:refname | head -n1)-$(git rev-parse --short HEAD)@$(git branch --show-current)"
	cd "$CURRENT_DIR"
	exit 0
fi

if [ "$CLEANUP_RUNNER" = true ]; then
	rmPrebuilts
	exit 0
fi

if [ "$DISABLE_LKM" = false ] && [ "$ENABLE_KSU" = true ]; then
	echo -e "${YELLOW}WARNING: Since KernelSU v3.0.0, GKI mode was deprecated. It works but you get a annoying warning in the manager, which you can't get rid of.${NC}"
	echo -e "${YELLOW}So we suppress KSU to be LKM mode which is fake obviously.${NC}"
	echo -e "${YELLOW}When you don't want this, add the \"--disableFakeLKM\" flag to the setup_buildchain.sh${NC}"
fi

if [ "$CLEAN_KERNEL" = true ]; then
	if [ -d "$KERNELBUILD/common" ]; then
		rm -rf "$KERNELBUILD/common"
	fi
fi

if [ ! -d "$KERNELBUILD" ]; then
	mkdir "$KERNELBUILD"
fi

if [ "$ENABLE_RUNNER" = true ]; then
	if [ -d "$KERNELBUILD/common" ]; then
		rm -rf "$KERNELBUILD/common"
	fi

	if [ -d "$KERNELBUILD/susfs4ksu" ]; then
		rm -rf "$KERNELBUILD/susfs4ksu"
	fi

	getEverything

	if [ ! -d "$PREBUILTS" ]; then
		if [ ! -d "$BUILDCHAIN" ]; then
			getAOSPBuildtools
		fi
		copyPrebuilts
	fi

else
	if [ ! -d "$KERNELBUILD/common" ]; then
		getEverything
	fi

	if [ ! -d "$PREBUILTS" ]; then
		if [ ! -d "$BUILDCHAIN" ]; then
			getAOSPBuildtools
		fi
		movePrebuilts
		removeAOSPBuildchain
	fi
fi

[ -d "$KERNELBUILD/AK3" ] || getAnyKernel

# Always update state files so build_kernel.sh picks up the current configuration
[ "$ENABLE_SUKI" = true ]  && touch "$KERNELBUILD/.config_suki"  || rm -f "$KERNELBUILD/.config_suki"
[ "$ENABLE_KSU" = true ]   && touch "$KERNELBUILD/.config_ksu"   || rm -f "$KERNELBUILD/.config_ksu"
[ "$ENABLE_KSU_NEXT" = true ] && touch "$KERNELBUILD/.config_ksu_next" || rm -f "$KERNELBUILD/.config_ksu_next"
[ "$ENABLE_SUSFS" = true ] && touch "$KERNELBUILD/.config_susfs" || rm -f "$KERNELBUILD/.config_susfs"
[ "$ENABLE_BBG" = true ]   && touch "$KERNELBUILD/.config_bbg"   || rm -f "$KERNELBUILD/.config_bbg"
