#!/bin/bash
# Installation script for RTL8733BS Bluetooth driver

set -e

KERNEL_VERSION=${1:-$(uname -r)}
FIRMWARE_DIR="/lib/firmware/rtl_bt"
MODULE_DIR="/lib/modules/$KERNEL_VERSION/kernel/drivers/bluetooth"

echo "Installing RTL8733BS Bluetooth driver for kernel $KERNEL_VERSION"

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root (use sudo)"
    exit 1
fi

# Build module
echo "Building btrtl module..."
make clean
make KVER=$KERNEL_VERSION

# Install firmware
echo "Installing firmware files..."
mkdir -p $FIRMWARE_DIR
cp rtl8723fs_fw.bin $FIRMWARE_DIR/
cp rtl8723fs_config.bin $FIRMWARE_DIR/
chmod 644 $FIRMWARE_DIR/rtl8723fs_*.bin

# Install module
echo "Installing btrtl module..."
mkdir -p $MODULE_DIR
cp btrtl.ko $MODULE_DIR/
depmod -a $KERNEL_VERSION

# Reload drivers
echo "Reloading Bluetooth drivers..."
modprobe -r hci_uart btrtl 2>/dev/null || true
modprobe btrtl
modprobe hci_uart

# Restart bluetooth service
echo "Restarting bluetooth service..."
systemctl restart bluetooth 2>/dev/null || true

echo ""
echo "Installation complete!"
echo ""
echo "Verify with: hciconfig hci0"
echo "Expected: UP RUNNING with valid BD Address"
