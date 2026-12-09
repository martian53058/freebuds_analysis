10160fa4 2de9f341 push.w   {r0, r1, r4, r5, r6, r7, r8, lr}
10160fa8 0746     mov      r7, r0
10160faa 0e46     mov      r6, r1
10160fac 1046     mov      r0, r2
10160fae 1946     mov      r1, r3
10160fb0 ddf82080 ldr.w    r8, [sp, #0x20]
10160fb4 fff7caff bl       #0x10160f4c
10160fb8 0546     mov      r5, r0
10160fba 48b9     cbnz     r0, #0x10160fd0
10160fbc 0122     movs     r2, #1
10160fbe 1e49     ldr      r1, [pc, #0x78]
10160fc0 1e48     ldr      r0, [pc, #0x78]
10160fc2 6df059fb bl       #0x101ce678
10160fc6 2c46     mov      r4, r5
10160fc8 2046     mov      r0, r4
10160fca 02b0     add      sp, #8
10160fcc bde8f081 pop.w    {r4, r5, r6, r7, r8, pc}
10160fd0 e0f7adfa bl       #0x1014152e
10160fd4 84b2     uxth     r4, r0
10160fd6 a8f80040 strh.w   r4, [r8]
10160fda 1cb9     cbnz     r4, #0x10160fe4
10160fdc 2846     mov      r0, r5
10160fde e0f763fa bl       #0x101414a8
10160fe2 f1e7     b        #0x10160fc8
10160fe4 0234     adds     r4, #2
10160fe6 a0b2     uxth     r0, r4
10160fe8 a8f80000 strh.w   r0, [r8]
10160fec 6df058fa bl       #0x101ce4a0
10160ff0 0446     mov      r4, r0
10160ff2 40b9     cbnz     r0, #0x10161006
10160ff4 2846     mov      r0, r5
10160ff6 e0f757fa bl       #0x101414a8
10160ffa 0122     movs     r2, #1
10160ffc 0e49     ldr      r1, [pc, #0x38]
10160ffe 1048     ldr      r0, [pc, #0x40]
10161000 6df03afb bl       #0x101ce678
10161004 e0e7     b        #0x10160fc8
10161006 2b2f     cmp      r7, #0x2b
10161008 0bd1     bne      #0x10161022
1016100a 592e     cmp      r6, #0x59
1016100c 09d0     beq      #0x10161022
1016100e b8f80030 ldrh.w   r3, [r8]
10161012 0122     movs     r2, #1
10161014 0193     str      r3, [sp, #4]
10161016 0b49     ldr      r1, [pc, #0x2c]
10161018 3b46     mov      r3, r7
1016101a 0b48     ldr      r0, [pc, #0x2c]
1016101c 0096     str      r6, [sp]
1016101e 6df02bfb bl       #0x101ce678
10161022 b8f80020 ldrh.w   r2, [r8]
10161026 2846     mov      r0, r5
10161028 2770     strb     r7, [r4]
1016102a 6670     strb     r6, [r4, #1]
1016102c 023a     subs     r2, #2
1016102e a11c     adds     r1, r4, #2
10161030 e0f791fa bl       #0x10141556
10161034 d2e7     b        #0x10160fdc
