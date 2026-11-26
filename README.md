# OpenWrt for Radxa E24C (clean, official source)

Official OpenWrt has no E24C image yet (only the E20C). This kit adds the E24C to
the official OpenWrt source and builds it. No iStoreOS, nothing extra.

What the patch adds on top of OpenWrt main (commit 15df7fc):
- E24C device tree with the RTL8367RB switch driven by the mainline `rtl8365mb` DSA driver
  (based on Jonas Karlman's upstream E24C patches)
- Ports: **WAN** = the port marked WAN, **LAN1–LAN3** bridged as `br-lan` (192.168.1.1)
- Port LEDs, SYS status LED, USER and MASKROM buttons, microSD, eMMC, NVMe, USB
- Fix for the known slow-upload bug (TSO removed in the DTS, RX checksum off on eth0)
- U-Boot: the E20C U-Boot (same RK3528 chip, same DDR blob)

## 1. Build it (free, no Linux PC needed): GitHub Actions

1. Make a new **empty** repository on github.com (e.g. `openwrt-e24c`).
2. Upload everything in this folder, **including the hidden `.github` folder**
   (drag the whole folder contents into "Add file > Upload files").
3. Open the **Actions** tab > "Build OpenWrt for Radxa E24C" > **Run workflow**.
4. Wait about 1.5–3 hours. When it turns green, download the **openwrt-radxa-e24c** artifact (zip).

You'll get `openwrt-rockchip-armv8-radxa_e24c-squashfs-sysupgrade.img.gz` (use this one)
and an `ext4` version.

Local alternative: on Ubuntu 22.04/24.04 or WSL2, run `./build.sh`.

## 2. Flash

### microSD (most units)
1. Unzip the `.img.gz` to get the `.img`.
2. Write it with balenaEtcher or Rufus (whole card).
3. Insert the card, plug in 12 V, wait about 1 minute.
4. Connect your PC to **LAN1**, open http://192.168.1.1, user `root`, no password. Set a password first.
5. Connect your internet cable to **WAN**.

### Important: why it may not boot from the SD card
The RK3528 tries **SPI flash, then eMMC, then microSD**. The E24C ships with either eMMC
or SPI flash (never both):

- **eMMC unit with Radxa OS or iStoreOS on it:** it boots the eMMC and ignores your card.
  Write OpenWrt straight to the eMMC instead: hold MASKROM, plug in power, connect the Type-C
  port to the PC, and write the `.img` with RKDevTool (Windows) or
  `rkdeveloptool db rk3528_spl_loader_v1.07.104.bin` then `rkdeveloptool wl 0 openwrt-...img`
  (Linux). The loader file is on Radxa's E24C download page.
- **SPI-flash unit:** Radxa's SPI bootloader starts first and then loads OpenWrt from the card.
  If it doesn't, erase the SPI flash with RKDevTool in Maskrom mode (Radxa docs: "Erase / Flash SPI
  Flash"). After that the SD card's own U-Boot is used.

## 3. If something goes wrong, send me this
- **No network/web page:** connect to LAN1, set the PC to the fixed IP 192.168.1.2, and try `ssh root@192.168.1.1`.
- **Serial console** (best): the Type-C port is also a UART. Use 1500000 baud, 8N1
  (PuTTY on the COM port that appears). Copy the full boot log.
- Over SSH: `dmesg | grep -iE "rtl8365|stmmac|dsa"`, `ip link`, `cat /etc/config/network`.

## 4. Upgrading later
Re-run the workflow, then in LuCI go to System > Backup/Flash firmware and use the new
`squashfs-sysupgrade.img.gz` (keep settings).
