TARGET=aarch64-unknown-none
KERNEL=target/$(TARGET)/release/kaycios

.PHONY: all clean run

all:
	cargo build --release --target $(TARGET)
	mkdir -p Build
	cp $(KERNEL) Build/kaycios.elf

run: all
	qemu-system-aarch64 -machine virt,gic-version=2 -cpu cortex-a57 -m 512M -nographic -monitor none -kernel Build/kaycios.elf

clean:
	cargo clean
	rm -rf Build
