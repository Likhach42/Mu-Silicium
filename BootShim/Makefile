ARCH				= arm64
TARGET				= aarch64-linux-gnu
CC					= clang
CFLAGS				= --target=$(TARGET)
OBJCOPY				= llvm-objcopy
XNUP_BASE			?= 0xF0000000

all: BootShim.elf BootShim.bin

BootShim.bin: BootShim.elf
	$(OBJCOPY) -O binary $< $@

BootShim.elf: BootShim.S
	$(CC) ${CFLAGS} -c $< -o $@ -DREQUIRES_KERNEL_HEADER=$(REQUIRES_KERNEL_HEADER) -DPAYLOAD_BASE=$(PAYLOAD_BASE) -DPAYLOAD_SIZE=$(PAYLOAD_SIZE) -DXNUP_BASE=$(XNUP_BASE)

BootShim.S:
