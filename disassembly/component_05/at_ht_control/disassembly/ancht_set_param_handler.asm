0x101a0bfc  7fb5        push     {r0, r1, r2, r3, r4, r5, r6, lr}
0x101a0bfe  294b        ldr      r3, [pc, #0xa4]
0x101a0c00  1b68        ldr      r3, [r3]
0x101a0c02  0393        str      r3, [sp, #0xc]
0x101a0c04  4ff00003    mov.w    r3, #0
0x101a0c08  18b9        cbnz     r0, #0x101a0c12
0x101a0c0a  2748        ldr      r0, [pc, #0x9c]
0x101a0c0c  0af07cfc    bl       #0x101ab508
0x101a0c10  2ae0        b        #0x101a0c68
0x101a0c12  0026        movs     r6, #0
0x101a0c14  2549        ldr      r1, [pc, #0x94]
0x101a0c16  02aa        add      r2, sp, #8
0x101a0c18  0296        str      r6, [sp, #8]
0x101a0c1a  2df0f5fb    bl       #0x101ce408
0x101a0c1e  2349        ldr      r1, [pc, #0x8c]
0x101a0c20  02aa        add      r2, sp, #8
0x101a0c22  0546        mov      r5, r0
0x101a0c24  3046        mov      r0, r6
0x101a0c26  2df0effb    bl       #0x101ce408
0x101a0c2a  2049        ldr      r1, [pc, #0x80]
0x101a0c2c  0446        mov      r4, r0
0x101a0c2e  02aa        add      r2, sp, #8
0x101a0c30  3046        mov      r0, r6
0x101a0c32  2df0e9fb    bl       #0x101ce408
0x101a0c36  0028        cmp      r0, #0
0x101a0c38  e7d0        beq      #0x101a0c0a
0x101a0c3a  002c        cmp      r4, #0
0x101a0c3c  e5d0        beq      #0x101a0c0a
0x101a0c3e  2df06bfd    bl       #0x101ce718
0x101a0c42  0646        mov      r6, r0
0x101a0c44  2046        mov      r0, r4
0x101a0c46  2df067fd    bl       #0x101ce718
0x101a0c4a  c4b2        uxtb     r4, r0
0x101a0c4c  2846        mov      r0, r5
0x101a0c4e  2df063fd    bl       #0x101ce718
0x101a0c52  0a2c        cmp      r4, #0xa
0x101a0c54  c5b2        uxtb     r5, r0
0x101a0c56  2246        mov      r2, r4
0x101a0c58  2946        mov      r1, r5
0x101a0c5a  f3b2        uxtb     r3, r6
0x101a0c5c  01d8        bhi      #0x101a0c62
0x101a0c5e  052d        cmp      r5, #5
0x101a0c60  0bd9        bls      #0x101a0c7a
0x101a0c62  1348        ldr      r0, [pc, #0x4c]
0x101a0c64  0af050fc    bl       #0x101ab508
0x101a0c68  0e4b        ldr      r3, [pc, #0x38]
0x101a0c6a  1a68        ldr      r2, [r3]
0x101a0c6c  039b        ldr      r3, [sp, #0xc]
0x101a0c6e  5a40        eors     r2, r3
0x101a0c70  4ff00003    mov.w    r3, #0
0x101a0c74  13d0        beq      #0x101a0c9e
0x101a0c76  2df0d7ff    bl       #0x101cec28
0x101a0c7a  0e48        ldr      r0, [pc, #0x38]
0x101a0c7c  0af044fc    bl       #0x101ab508
0x101a0c80  8df80450    strb.w   r5, [sp, #4]
0x101a0c84  8df80540    strb.w   r4, [sp, #5]
0x101a0c88  8df80660    strb.w   r6, [sp, #6]
0x101a0c8c  0198        ldr      r0, [sp, #4]
0x101a0c8e  fef769fd    bl       #0x1019f764
0x101a0c92  10b1        cbz      r0, #0x101a0c9a
0x101a0c94  0448        ldr      r0, [pc, #0x10]
0x101a0c96  0af037fc    bl       #0x101ab508
0x101a0c9a  0748        ldr      r0, [pc, #0x1c]
0x101a0c9c  b6e7        b        #0x101a0c0c
0x101a0c9e  0020        movs     r0, #0
0x101a0ca0  04b0        add      sp, #0x10
0x101a0ca2  70bd        pop      {r4, r5, r6, pc}
