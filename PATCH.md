# Patch for Linux kernel btrtl driver to support RTL8733BS/RTL8723FS

This patch adds support for the RTL8733BS Bluetooth chip (marketed as RTL8723FS) to the Linux kernel's btrtl driver.

## Changes

### 1. Added IC_INFO entry for hci_rev=0xf (RTL8723FS)

Location: After line 180 in the ic_id_table array

```diff
 	/* 8723DS */
 	{ IC_INFO(RTL_ROM_LMP_8723B, 0xd, 0x8, HCI_UART),
 	  .config_needed = true,
 	  .has_rom_version = true,
 	  .fw_name  = "rtl_bt/rtl8723ds_fw",
 	  .cfg_name = "rtl_bt/rtl8723ds_config",
 	  .hw_info  = "rtl8723ds" },
+	/* 8723FS / 8733BS */
+	{ IC_INFO(RTL_ROM_LMP_8723B, 0xf, 0xb, HCI_UART),
+	  .config_needed = true,
+	  .has_rom_version = true,
+	  .fw_name  = "rtl_bt/rtl8723fs_fw",
+	  .cfg_name = "rtl_bt/rtl8723fs_config",
+	  .hw_info  = "rtl8723fs" },
```

### 2. Added project ID 19 to project_id_to_lmp_subver table

Location: After line 674 in the project_id_to_lmp_subver array

```diff
 		{ RTL_ROM_LMP_8852A, 18 },	/* 8852A */
+		{ RTL_ROM_LMP_8723B, 19 },	/* 8723FS */
 		{ RTL_ROM_LMP_8852A, 20 },	/* 8852B */
```

## Technical Details

The RTL8733BS chip reports:
- `hci_ver=0x0b` (11)
- `hci_rev=0x000f` (15)
- `lmp_ver=0x0b` (11) 
- `lmp_subver=0x8723`
- Firmware project ID: 19

Without this patch, the kernel fails to recognize the chip with error:
```
Bluetooth: hci0: RTL: unknown project id 19
```

## Applying the Patch

### As Out-of-Tree Module (Recommended for testing)

1. Copy btrtl.c from this repository
2. Build with provided Makefile
3. Load the module

### To Kernel Source (For permanent integration)

```bash
cd /usr/src/linux
patch -p1 < rtl8733bs-btrtl.patch
make modules
make modules_install
```

## Tested Kernels

- 6.12.57+deb13-amd64
- Should work on 6.x kernels with btrtl driver

## Upstream Status

This patch could be submitted upstream to:
- linux-bluetooth@vger.kernel.org
- Linux kernel mainline

The changes are minimal and follow existing patterns in the btrtl driver.
