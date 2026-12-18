#![no_std]
#![no_main]

use core::arch::global_asm;
use core::panic::PanicInfo;
use core::ptr::{read_volatile, write_volatile};

global_asm!(include_str!("boot.S"));

// QEMU virt machine's first PL011 UART.
const UART0_BASE: usize = 0x0900_0000;
const UART_DR: *mut u32 = UART0_BASE as *mut u32;
const UART_FR: *const u32 = (UART0_BASE + 0x18) as *const u32;
const UART_TXFF: u32 = 1 << 5;

fn uart_write_byte(byte: u8) {
    unsafe {
        while read_volatile(UART_FR) & UART_TXFF != 0 {}
        write_volatile(UART_DR, byte as u32);
    }
}

fn uart_write_str(message: &str) {
    for byte in message.bytes() {
        if byte == b'\n' {
            uart_write_byte(b'\r');
        }
        uart_write_byte(byte);
    }
}

#[no_mangle]
pub extern "C" fn kernel_main() -> ! {
    uart_write_str("\n================================\n");
    uart_write_str("          KayciOS v0.1          \n");
    uart_write_str("================================\n");
    uart_write_str("[OK] AArch64 boot entry reached\n");
    uart_write_str("[OK] Rust kernel is running\n");
    uart_write_str("[OK] PL011 UART output ready\n");
    uart_write_str("\nKayciOS: kernel is alive.\n");

    loop {
        unsafe {
            core::arch::asm!("wfe", options(nomem, nostack, preserves_flags));
        }
    }
}

#[panic_handler]
fn panic(_info: &PanicInfo) -> ! {
    uart_write_str("\n[PANIC] KayciOS kernel stopped.\n");
    loop {
        unsafe {
            core::arch::asm!("wfe", options(nomem, nostack, preserves_flags));
        }
    }
}
