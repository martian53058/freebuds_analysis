0x1019f4ac  2de9f341    push.w   {r0, r1, r4, r5, r6, r7, r8, lr}
0x1019f4b0  1426        movs     r6, #0x14
0x1019f4b2  4643        muls     r6, r0, r6
0x1019f4b4  3c4f        ldr      r7, [pc, #0xf0]
0x1019f4b6  0546        mov      r5, r0
0x1019f4b8  bb5d        ldrb     r3, [r7, r6]
0x1019f4ba  bc19        adds     r4, r7, r6
0x1019f4bc  5bb9        cbnz     r3, #0x1019f4d6
0x1019f4be  0346        mov      r3, r0
0x1019f4c0  0522        movs     r2, #5
0x1019f4c2  3a49        ldr      r1, [pc, #0xe8]
0x1019f4c4  3a48        ldr      r0, [pc, #0xe8]
0x1019f4c6  2ff0d7f8    bl       #0x101ce678
0x1019f4ca  6ff00504    mvn      r4, #5
0x1019f4ce  2046        mov      r0, r4
0x1019f4d0  02b0        add      sp, #8
0x1019f4d2  bde8f081    pop.w    {r4, r5, r6, r7, r8, pc}
0x1019f4d6  0346        mov      r3, r0
0x1019f4d8  0522        movs     r2, #5
0x1019f4da  3649        ldr      r1, [pc, #0xd8]
0x1019f4dc  3648        ldr      r0, [pc, #0xd8]
0x1019f4de  2ff0cbf8    bl       #0x101ce678
0x1019f4e2  bb5d        ldrb     r3, [r7, r6]
0x1019f4e4  012b        cmp      r3, #1
0x1019f4e6  02d1        bne      #0x1019f4ee
0x1019f4e8  0024        movs     r4, #0
0x1019f4ea  bc55        strb     r4, [r7, r6]
0x1019f4ec  efe7        b        #0x1019f4ce
0x1019f4ee  2369        ldr      r3, [r4, #0x10]
0x1019f4f0  23b1        cbz      r3, #0x1019f4fc
0x1019f4f2  9847        blx      r3
0x1019f4f4  0446        mov      r4, r0
0x1019f4f6  0028        cmp      r0, #0
0x1019f4f8  3ed1        bne      #0x1019f578
0x1019f4fa  b855        strb     r0, [r7, r6]
0x1019f4fc  1423        movs     r3, #0x14
0x1019f4fe  6c1c        adds     r4, r5, #1
0x1019f500  dff8c480    ldr.w    r8, [pc, #0xc4]
0x1019f504  03fb0575    mla      r5, r3, r5, r7
0x1019f508  2c4f        ldr      r7, [pc, #0xb0]
0x1019f50a  2b7d        ldrb     r3, [r5, #0x14]
