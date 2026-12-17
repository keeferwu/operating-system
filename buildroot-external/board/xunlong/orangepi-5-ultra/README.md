# Orange Pi 5 Ultra (RK3588) — HAOS board adaptation

Downstream adaptation of Home Assistant OS for the Xunlong Orange Pi 5 Ultra,
using the **vendor Rockchip 6.1 BSP kernel** (as required), while keeping the
HAOS boot flow (upstream U-Boot, A/B slots, RAUC, SPL/hybrid partition table).

The Orange Pi 5 Ultra is electrically near-identical to the Orange Pi 5 Max
(same RK3588, AP6611S WiFi/BT, RTL8125BG 2.5GbE, LPDDR5, same storage layout);
the only difference is one HDMI output replaced by an HDMI input. This board
directory is therefore a sibling of `../orangepi-5-max/` and differs only in
board identity, DTB name and U-Boot defconfig. Vendor kernel hdmirx (HDMI
input) support is out of scope for HAOS.


## Pinned components

| Component | Value |
|---|---|
| Kernel | https://github.com/orangepi-xunlong/linux-orangepi.git branch `orange-pi-6.1-rk35xx`, commit `f6eedab0cbe9b4be3f855661a0a7e7008812d40a` (Linux 6.1.99 vendor BSP) |
| Kernel config | vendor `rockchip_linux_defconfig` + HAOS fragments (`kernel/v6.18.y/{haos,docker,device-support,device-support-wireless}.config`) + board `kernel.config` |
| DTB | `rockchip/rk3588-orangepi-5-ultra.dtb` |
| U-Boot | upstream v2026.04, `orangepi-5-ultra-rk3588` defconfig (binman `u-boot-rockchip.bin`) |
| ATF (BL31) | rkbin `3e288fe8` → `bin/rk35/rk3588_bl31_v1.56.elf` |
| DDR (TPL) | rkbin `3e288fe8` → `bin/rk35/rk3588_ddr_lp4_2112MHz_lp5_2400MHz_v1.24.bin` |
| Console | `ttyFIQ0` (fiq-debugger on UART2, 1500000 baud) |

## Key decisions

1. **Bootloader stays upstream U-Boot.** The HAOS boot script (`uboot-boot.ush`),
   the `fileenv` patch, env-based A/B boot state and RAUC integration require a
   modern U-Boot; the vendor 2017.09 U-Boot is not usable here. U-Boot loads the
   vendor kernel DTB, so kernel/U-Boot DT compatibility must be verified on
   hardware (Phase 5).
2. **Supervisor machine name = `qemuarm-64` (interim).** The Supervisor has no
   `orangepi-5-ultra` machine; unknown machine names break container image pulls
   at build time (`ghcr.io/home-assistant/{machine}-homeassistant`). We reuse the
   generic aarch64 machine (same as `generic_aarch64_defconfig`). Replace with a
   dedicated machine name once Supervisor supports it.
3. **EROFS compression = lz4hc.** The 6.1 vendor kernel has no EROFS LZMA/ZSTD,
   fragments or ztailpacking support, so those options from the mainline-based
   boards are disabled here.
4. **Onboard WiFi/BT = AP6611S (Synaptics SYN43711)** driven by the vendor
   `bcmdhd` SDIO driver (`CONFIG_AP6XXX=m`). Firmware is provided by the
   `ap6611s-firmware` package (from armbian/firmware) into
   `/lib/firmware/ap6275p/`; Bluetooth firmware `SYN43711A0.hcd` into
   `/lib/firmware/` and `/lib/firmware/brcm/`.
5. **2.5GbE RTL8125BG** uses the mainline-style `r8169` driver present in the
   vendor tree.

## Hardware bring-up notes (Phase 5 checklist)

- Boot chain: MaskROM → `u-boot-rockchip.bin` (idbloader@32K) → `boot.scr` →
  vendor 6.1 kernel via `booti`. If the vendor DTB is incompatible with
  upstream U-Boot fixups, try `fdt rm /chosen` before boot or adjust addresses.
- Bluetooth: the vendor DTS uses `bluetooth-platdata` (no serdev auto-probe).
  Attach from userspace, e.g.
  `hciattach -n -s 1500000 /dev/ttyS7 bcm43xx 1500000 flow - /lib/firmware/SYN43711A0.hcd`
  (needs `rfkill unblock all` first; consider a systemd unit in a board overlay
  once verified).
- WiFi: `dhd.ko` auto-loads after the rfkill-rk driver powers the module and
  SDIO enumerates; firmware paths are compiled in via `CONFIG_BCMDHD_FW_PATH` /
  `CONFIG_BCMDHD_NVRAM_PATH`.
- Verify: A/B slot switching + RAUC OTA, eMMC/SD/NVMe, 2.5GbE, USB, fan/thermal,
  docker/cgroup v2, os-agent.

## Known risks / open items

- The shared kernel fragments are written for v6.18.y; symbols unknown to 6.1
  only produce warnings in `make linux-check-dotconfig`, but each warning must
  be reviewed for HAOS-critical options (RAUC/dm-verity, docker, AppArmor).
- `patches/linux/0001-ipv6-...patch` (top-level patch dir) must apply to 6.1
  (context matches; offsets may differ).
- Out-of-tree modules (`rtl88x2bu`, `rtl8821cu`, `gasket`, `v4l2loopback`)
  build against 6.1 — generally supported, verify during build.
- `BR2_PACKAGE_OS_AGENT_BOARD="OrangePi5Max"` is not a known os-agent board;
  it falls back to generic behavior (no board-specific extras).

## Build

```sh
make orangepi_5_ultra        # inside the HAOS build container/environment
```
