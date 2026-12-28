#!/usr/bin/env bash
# Builds Death’s Kernel for the Galaxy A55 and packs the zip for the recovery.
#
#   ./build.sh [KSUNext | KernelSU | SukiSU | NoRoot]
#
# It fetches the compiler, the root driver and AnyKernel3 at the commits in deaths-kernel/pins.json. All that it makes
# goes to out/, and the zip to out/zip/. Set CLANG to a folder with bin/clang to use a compiler that is already there.
# Ubuntu 24.04 needs: bc bison flex libssl-dev libelf-dev cpio zip jq dwarves git curl
set -euo pipefail
cd "$(dirname "$0")"
manager=${1:-KSUNext}
files=$PWD/deaths-kernel
out=$PWD/out
clang=${CLANG:-$out/clang}
pin() { jq -r --arg manager "$manager" ".managers[] | select(.zip == \$manager) | $1" "$files/pins.json"; }
name=$(pin .name)
[[ -n $name ]] || { echo "usage: $0 [$(jq -r '[.managers[].zip] | join(" | ")' "$files/pins.json")]"; exit 2; }
repo=$(pin '.repo // empty')
driver=$(pin '.driver // empty')
version=$(jq -er .version "$files/pins.json")
suffix=$(jq -er .suffix "$files/pins.json")
readarray -t variables < <(pin '.make // [] | .[]')
mkdir -p "$out/zip"

if [[ ! -x $clang/bin/clang ]]; then
    mkdir -p "$clang"
    curl --proto '=https' -fsSL --retry 3 \
        "$(jq -er '.clang | "\(.repo)/+archive/\(.commit)/\(.folder).tar.gz"' "$files/pins.json")" |
        tar -xz -C "$clang"
fi
if [[ ! -d $out/anykernel ]]; then
    git clone -q "$(jq -er .anykernel.repo "$files/pins.json")" "$out/anykernel"
    git -C "$out/anykernel" checkout -q "$(jq -er .anykernel.commit "$files/pins.json")"
fi

# drivers/kernelsu is a link to KernelSU/kernel, and the menu of settings reads that folder for every build.
rm -rf KernelSU "$out/drivers/kernelsu"
if [[ -n $repo ]]; then
    # With the history: the drivers count their commits for the version number.
    git clone -q --filter=blob:none --no-checkout "$repo" KernelSU
    git -C KernelSU checkout -q "$(pin .commit)"
    option=-e
else
    mkdir -p KernelSU/kernel
    touch KernelSU/kernel/Kconfig
    option=-d
fi

# Empty, so that the name of the kernel does not end in the commit.
true > .scmversion
build=(make O="$out" ARCH=arm64 LLVM="$clang/bin/" LOCALVERSION="$suffix" "${variables[@]}")
"${build[@]}" deaths_a55x_defconfig
scripts/config --file "$out/.config" "$option" KSU
"${build[@]}" olddefconfig
"${build[@]}" -j"$(nproc)" Image
release=$(<"$out/include/config/kernel.release")
[[ $release == "$version$suffix" ]] || { echo "The kernel is called $release and not $version$suffix"; exit 1; }

# The phone keeps its own modules. Each symbol that they take has to be here with the checksum that they know, and the
# root driver has to be the one that belongs to the app.
awk 'NR == FNR { have[$2] = $1; next }
    have[$2] != $1 { print "The modules of the phone want " $2 " " $1 " and not " have[$2]; bad = 1 }
    END { exit bad }' "$out/vmlinux.symvers" "$files/stock-symbols.txt"
image=$out/arch/arm64/boot/Image
diff <(grep -aoE 'welcome to KernelSU version [0-9]+' "$image" | sort -u) \
    <(if [[ -n $driver ]]; then echo "welcome to KernelSU version $driver"; fi)

sed "s/@MANAGER@/$name/" "$files/anykernel.sh" > "$out/anykernel/anykernel.sh"
cp "$image" "$out/anykernel/Image"
zip=$out/zip/$(jq -er .file "$files/pins.json")-$version-$manager.zip
rm -f "$zip"
(cd "$out/anykernel" && zip -q -r -9 "$zip" META-INF tools anykernel.sh Image LICENSE)
echo "$zip"
