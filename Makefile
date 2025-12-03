obj-m += btrtl.o

KVER ?= $(shell uname -r)
KDIR := /lib/modules/$(KVER)/build
PWD := $(shell pwd)

all:
	$(MAKE) -C $(KDIR) M=$(PWD) modules

clean:
	$(MAKE) -C $(KDIR) M=$(PWD) clean

install: all
	sudo cp btrtl.ko /lib/modules/$(KVER)/kernel/drivers/bluetooth/
	sudo depmod -a $(KVER)

.PHONY: all clean install
