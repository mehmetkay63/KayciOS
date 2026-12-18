.section .text.boot
.global _start
.type _start, %function

_start:
    // QEMU may enter a bare-metal image at EL2. Move to EL1 when needed.
    mrs     x0, CurrentEL
    cmp     x0, #0x8
    b.ne    .Lentered_el1

    mov     x0, #0x80000000
    msr     hcr_el2, x0          // EL1 uses AArch64
    mov     x0, #0x3c5           // Mask exceptions; return to EL1h
    msr     spsr_el2, x0
    adr     x0, .Lentered_el1
    msr     elr_el2, x0
    isb
    eret

.Lentered_el1:
    msr     daifset, #0xf
    ldr     x0, =__stack_top
    mov     sp, x0

    // Clear .bss before entering Rust.
    ldr     x0, =__bss_start
    ldr     x1, =__bss_end
.Lclear_bss:
    cmp     x0, x1
    b.hs    .Lbss_done
    str     xzr, [x0], #8
    b       .Lclear_bss

.Lbss_done:
    bl      kernel_main

.Lhalt:
    wfe
    b       .Lhalt

.size _start, . - _start
