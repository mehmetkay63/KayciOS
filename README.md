# KayciOS

KayciOS is an experimental AArch64 operating-system project written in Rust and
AArch64 Assembly. The first milestone is a small bare-metal kernel that boots
on QEMU's `virt` machine and writes diagnostics to its PL011 serial console.

> Status: early bring-up. The current kernel is a boot/UART milestone, not a
> complete operating system.

## Goals

- AArch64 boot and exception-level setup
- Serial logging and panic reporting
- Physical memory management
- Exceptions, interrupts, and timer
- Cooperative/preemptive task scheduling
- Storage and a filesystem
- Framebuffer graphics, input, and a desktop shell
- Small native applications

## Current layout

```text
.cargo/config.toml   Cargo target and linker configuration
src/boot.S           AArch64 entry point and EL2-to-EL1 transition
src/main.rs          no_std Rust kernel and PL011 UART output
linker.ld            Kernel memory layout
Makefile             Build and QEMU run shortcuts
```

## Build on Termux

Install the required packages (package names can vary by Termux repository):

```sh
pkg update
pkg install rust clang lld make qemu-system-aarch64
rustup target add aarch64-unknown-none
```

If your Termux repository does not provide `qemu-system-aarch64`, use the
QEMU package available for your device or build/test in the GitHub Actions
workflow.

Build:

```sh
make
```

Run:

```sh
make run
```

The expected serial output includes `KayciOS: kernel is alive.`

## Build with Cargo

```sh
cargo build --release --target aarch64-unknown-none
```

The ELF output is written to
`target/aarch64-unknown-none/release/kaycios`.

## QEMU

```sh
qemu-system-aarch64 \
  -machine virt,gic-version=2 \
  -cpu cortex-a57 \
  -m 512M \
  -nographic \
  -monitor none \
  -kernel target/aarch64-unknown-none/release/kaycios
```

Stop QEMU with `Ctrl-A`, then `X` in the serial console.

## Development rule

Every subsystem should arrive with a build check and, where practical, a QEMU
smoke test. Do not mark a feature complete until it has been tested.

## License

No license has been selected yet. All rights are reserved by the repository
owner unless a license is added.
