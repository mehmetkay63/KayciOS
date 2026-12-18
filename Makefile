TARGET=aarch64-unknown-none
KERNEL=target/$(TARGET)/release/kaycios

.PHONY: all clean run

all:
	cargo build --release --target $(TARGET)

run: all
	qemu-system-aarch64 -machine virt,gic-version=2 -cpu cortex-a57 -m 512M -nographic -monitor none -kernel $(KERNEL)

clean:
	cargo clean
