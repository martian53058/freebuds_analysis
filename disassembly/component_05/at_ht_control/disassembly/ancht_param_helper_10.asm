0x1019f390  2de9f743    push.w   {r0, r1, r2, r4, r5, r6, r7, r8, sb, lr}
0x1019f394  1427        movs     r7, #0x14
0x1019f396  4743        muls     r7, r0, r7
0x1019f398  3c4e        ldr      r6, [pc, #0xf0]
0x1019f39a  0546        mov      r5, r0
0x1019f39c  16f80780    ldrb.w   r8, [r6, r7]
0x1019f3a0  06eb0709    add.w    sb, r6, r7
0x1019f3a4  b8f1000f    cmp.w    r8, #0
0x1019f3a8  0dd0        beq      #0x1019f3c6
0x1019f3aa  0346        mov      r3, r0
0x1019f3ac  0522        movs     r2, #5
0x1019f3ae  3849        ldr      r1, [pc, #0xe0]
0x1019f3b0  3848        ldr      r0, [pc, #0xe0]
0x1019f3b2  cdf80080    str.w    r8, [sp]
0x1019f3b6  2ff05ff9    bl       #0x101ce678
0x1019f3ba  6ff00504    mvn      r4, #5
0x1019f3be  2046        mov      r0, r4
0x1019f3c0  03b0        add      sp, #0xc
0x1019f3c2  bde8f083    pop.w    {r4, r5, r6, r7, r8, sb, pc}
0x1019f3c6  0346        mov      r3, r0
0x1019f3c8  0522        movs     r2, #5
0x1019f3ca  3349        ldr      r1, [pc, #0xcc]
0x1019f3cc  3348        ldr      r0, [pc, #0xcc]
0x1019f3ce  2ff053f9    bl       #0x101ce678
0x1019f3d2  2846        mov      r0, r5
0x1019f3d4  fff7baff    bl       #0x1019f34c
0x1019f3d8  0446        mov      r4, r0
0x1019f3da  38b1        cbz      r0, #0x1019f3ec
0x1019f3dc  d9f80830    ldr.w    r3, [sb, #8]
0x1019f3e0  b3fa83f3    clz      r3, r3
0x1019f3e4  5b09        lsrs     r3, r3, #5
0x1019f3e6  f355        strb     r3, [r6, r7]
0x1019f3e8  0024        movs     r4, #0
0x1019f3ea  e8e7        b        #0x1019f3be
0x1019f3ec  d9f80430    ldr.w    r3, [sb, #4]
