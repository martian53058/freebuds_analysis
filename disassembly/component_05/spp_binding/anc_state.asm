1015e860 30b5     push     {r4, r5, lr}
1015e862 204b     ldr      r3, [pc, #0x80]
1015e864 87b0     sub      sp, #0x1c
1015e866 1b68     ldr      r3, [r3]
1015e868 0593     str      r3, [sp, #0x14]
1015e86a 4ff00003 mov.w    r3, #0
1015e86e 0023     movs     r3, #0
1015e870 adf80830 strh.w   r3, [sp, #8]
1015e874 fff7ccff bl       #0x1015e810
1015e878 0223     movs     r3, #2
1015e87a 0125     movs     r5, #1
1015e87c adf80e30 strh.w   r3, [sp, #0xe]
1015e880 0df10a03 add.w    r3, sp, #0xa
1015e884 0493     str      r3, [sp, #0x10]
1015e886 02ab     add      r3, sp, #8
1015e888 adf80a00 strh.w   r0, [sp, #0xa]
1015e88c 0093     str      r3, [sp]
1015e88e 2a21     movs     r1, #0x2a
1015e890 2b46     mov      r3, r5
1015e892 2b20     movs     r0, #0x2b
1015e894 03aa     add      r2, sp, #0xc
1015e896 8df80c50 strb.w   r5, [sp, #0xc]
1015e89a 02f083fb bl       #0x10160fa4
1015e89e 0446     mov      r4, r0
1015e8a0 68b9     cbnz     r0, #0x1015e8be
1015e8a2 2a46     mov      r2, r5
1015e8a4 1049     ldr      r1, [pc, #0x40]
1015e8a6 1148     ldr      r0, [pc, #0x44]
1015e8a8 6ff0e6fe bl       #0x101ce678
1015e8ac 0d4b     ldr      r3, [pc, #0x34]
1015e8ae 1a68     ldr      r2, [r3]
1015e8b0 059b     ldr      r3, [sp, #0x14]
1015e8b2 5a40     eors     r2, r3
1015e8b4 4ff00003 mov.w    r3, #0
1015e8b8 11d0     beq      #0x1015e8de
1015e8ba 70f0b5f9 bl       #0x101cec28
1015e8be 2a46     mov      r2, r5
1015e8c0 bdf80a30 ldrh.w   r3, [sp, #0xa]
1015e8c4 0a49     ldr      r1, [pc, #0x28]
1015e8c6 0b48     ldr      r0, [pc, #0x2c]
1015e8c8 6ff0d6fe bl       #0x101ce678
1015e8cc 2046     mov      r0, r4
1015e8ce bdf80810 ldrh.w   r1, [sp, #8]
1015e8d2 fff76bf9 bl       #0x1015dbac
1015e8d6 2046     mov      r0, r4
1015e8d8 70f03ef8 bl       #0x101ce958
1015e8dc e6e7     b        #0x1015e8ac
1015e8de 07b0     add      sp, #0x1c
1015e8e0 30bd     pop      {r4, r5, pc}
