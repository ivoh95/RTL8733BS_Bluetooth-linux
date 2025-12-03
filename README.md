# RTL8733BS Bluetooth Driver for Linux

Patched kernel btrtl driver to support the RTL8733BS/RTL8723FS Bluetooth chip found in various tablets and devices.

## Hardware

- **Chip**: RTL8733BS (combo WiFi + Bluetooth)
- **Bluetooth Interface**: UART via serdev
- **HCI Version**: 0x0b (11)
- **HCI Revision**: 0x000f (15)
- **LMP Subversion**: 0x8723

## Problem

The RTL8733BS Bluetooth chip (also known as RTL8723FS) is not recognized by the stock Linux kernel btrtl driver. The chip reports `hci_rev=0xf` and uses firmware with project ID 19, both of which are missing from the kernel's ic_id_table and project_id_to_lmp_subver table.

## Solution

This repository provides:

1. **Patched btrtl.c**: Adds RTL8723FS support to the kernel driver
2. **Firmware files**: Working rtl8723fs firmware from PineNote project

### Changes Made

#### 1. Added IC_INFO entry (line 181-187)
```c
/* 8723FS / 8733BS */
{ IC_INFO(RTL_ROM_LMP_8723B, 0xf, 0xb, HCI_UART),
  .config_needed = true,
  .has_rom_version = true,
  .fw_name  = "rtl_bt/rtl8723fs_fw",
  .cfg_name = "rtl_bt/rtl8723fs_config",
  .hw_info  = "rtl8723fs" },
```

#### 2. Added project ID 19 (line 675)
```c
{ RTL_ROM_LMP_8723B, 19 },      /* 8723FS */
```

## Installation

### Build and Install Driver Module

```bash
# Build module for your running kernel
make

# Or specify kernel version
make KVER=6.12.57+deb13-amd64

# Install module
sudo cp btrtl.ko /lib/modules/$(uname -r)/kernel/drivers/bluetooth/
sudo depmod -a
```

### Install Firmware

```bash
sudo mkdir -p /lib/firmware/rtl_bt
sudo cp rtl8723fs_fw.bin /lib/firmware/rtl_bt/
sudo cp rtl8723fs_config.bin /lib/firmware/rtl_bt/
```

### Load Driver

```bash
# Reload Bluetooth stack
sudo modprobe -r hci_uart btrtl
sudo modprobe btrtl
sudo modprobe hci_uart
sudo systemctl restart bluetooth
```

### Verify

```bash
# Check if device is detected
hciconfig hci0

# Should show:
# hci0:   Type: Primary  Bus: UART
#         BD Address: XX:XX:XX:XX:XX:XX
#         UP RUNNING
```

## Firmware Source

Firmware files are from the PineNote project:
- https://gitlab.com/phodina/pinenote-firmware
- Files: rtl8723fs_fw (40404 bytes), rtl8723fs_config (25 bytes)

## Tested On

- Kernel: 6.12.57+deb13-amd64
- Device: Fusion5 tablet with RTL8733BS
- ACPI Device: OBDA8723:00
- UART: ttyS1 via serdev (serial0-0)

## Known Issues

- Minor warning on load: "Failed to read codec capabilities (-22)" - does not affect functionality

## Credits

- Firmware: PineNote project (Petr Hodina)
- Kernel btrtl driver: Linux kernel upstream (drivers/bluetooth/btrtl.c)
- Patch: Created to support RTL8733BS/RTL8723FS identification

## License

- btrtl.c: GPL (Linux kernel driver)
- Firmware: Realtek proprietary (redistributed from PineNote project)
