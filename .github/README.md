# Death’s Kernel for the Galaxy A55

A kernel for the Samsung Galaxy A55 5G, **SM-A556B** and **SM-A556E** (`a55x`, Exynos 1480). It is made for DeathUI 9
(One UI 9, Android 17).

| | |
| --- | --- |
| Linux | 6.1.196, the newest 6.1 long-term release of December 2026. The stock kernel is 6.1.93. |
| Root | KernelSU Next, KernelSU, SukiSU Nova, or none. Each one has its own zip. |
| SELinux | Enforcing, as on stock |
| Samsung's kernel protections | Off: RKP, KDP, DEFEX, PROCA, FIVE and DSMS |
| Other settings | Taken from the stock kernel |
| Drivers | The phone keeps its own modules. The zip replaces only the kernel in `boot`. |

It also lets USB sticks, mice and keyboards in on ports of One UI 9. The new system tells the USB driver in words whether
the phone is locked, but the driver of the A55 only knows numbers, so it blocked every device.

## Downloads

The zips are in the [releases](https://github.com/DeathThoughts/Deaths-Kernel/releases), and each release says what has been
tested. Take one zip and the app that belongs to it. The kernel only accepts that app.

| Zip | Root | App |
| --- | --- | --- |
| `Deaths-Kernel-…-KSUNext.zip` | KernelSU Next v3.4.2 | [KernelSU Next](https://github.com/KernelSU-Next/KernelSU-Next/releases/download/v3.4.2/KernelSU_Next_v3.4.2_33355-release.apk) |
| `Deaths-Kernel-…-KernelSU.zip` | KernelSU v3.3.2 | [KernelSU](https://github.com/tiann/KernelSU/releases/download/v3.3.2/KernelSU_v3.3.2_32767-release.apk) |
| `Deaths-Kernel-…-SukiSU.zip` | SukiSU Nova v3.0.0, the new name of SukiSU Ultra | [SukiSU Nova](https://github.com/SukiSU-Nova/SukiSU-Nova/releases/download/v3.0.0/SukiSU_Nova_v3.0.0_35000-arm64-v8a-release.apk) |
| `Deaths-Kernel-…-NoRoot.zip` | None | None |

## Install

1. **Have a way back first.** On this phone the recovery starts with the same kernel. If the kernel does not start, the
   recovery does not start either, and only Download mode works. Keep the `boot.img` of your firmware in a `.tar` for
   the AP slot of Odin. Flashing only that file keeps your data.
2. Flash one zip in the OrangeFox or TWRP of the DeathUI 9 pack. Do not use the official OrangeFox: it chooses the
   drivers by the version of the kernel, does not know this one, and Android does not start then.
3. Restart, and install the app of the zip.

- To change the root manager, remove the old app, flash the other zip and install its app.
- Leave SUSFS off. Its module `susfs_guard_lkm` most probably made a phone crash whenever it restarted.
- The bootloader has to be unlocked. Nobody has tried this kernel on another ROM than DeathUI 9.

If the phone restarts by itself, save `/proc/last_kmsg` right after that, before the next restart. It may have personal
data in it, so do not post it in public.

## Build

Ubuntu 24.04, about 15 GB of space:

```bash
sudo apt install bc bison flex libssl-dev libelf-dev cpio zip jq dwarves git curl
git clone --depth 1 https://github.com/DeathThoughts/Deaths-Kernel.git
cd Deaths-Kernel
./build.sh KSUNext    # or KernelSU, SukiSU, NoRoot
```

The script fetches the compiler of the stock kernel, the root driver and AnyKernel3 at the commits in
[`deaths-kernel/pins.json`](../deaths-kernel/pins.json). It stops if the phone's own modules would not load on the
result. [`stock-symbols.txt`](../deaths-kernel/stock-symbols.txt) has the names and checksums that they need. The zip
goes to `out/zip/`.

The workflow *Build* does the same in GitHub Actions, for all four zips. It only runs by hand.

## What is in the source

One commit has the tree of the [exynos1480 organisation](https://github.com/exynos1480/android_kernel_samsung_a55x),
Google's `android14-6.1` with a part of Samsung's source. The next one brings Google's `android14-6.1-lts` in. Every
change of our own has a commit after that, which says why it is there. The history of the two sources is in their own
repositories.

## Credits

- [exynos1480 organisation](https://github.com/exynos1480): the device tree
- Samsung and the Android kernel team of Google: the source
- [KernelSU](https://github.com/tiann/KernelSU), [KernelSU Next](https://github.com/KernelSU-Next/KernelSU-Next) and
  [SukiSU](https://github.com/SukiSU-Nova/SukiSU-Nova)
- [Thanatos](https://github.com/simplehima/thanatos-kernel): found that `struct usb_hub` has to keep its old layout
- [AnyKernel3](https://github.com/osm0sis/AnyKernel3) by osm0sis

The kernel is free software under the [GPL-2.0](../COPYING). You flash it at your own risk.
