0x101876b0  0322        movs     r2, #3
0x101876b2  0ed1        bne      #0x101876d2
0x101876b4  3b49        ldr      r1, [pc, #0xec]
0x101876b6  3c48        ldr      r0, [pc, #0xf0]
0x101876b8  46f0deff    bl       #0x101ce678
0x101876bc  4ff0ff30    mov.w    r0, #-1
0x101876c0  354b        ldr      r3, [pc, #0xd4]
0x101876c2  1a68        ldr      r2, [r3]
0x101876c4  039b        ldr      r3, [sp, #0xc]
0x101876c6  5a40        eors     r2, r3
0x101876c8  4ff00003    mov.w    r3, #0
0x101876cc  61d0        beq      #0x10187792
0x101876ce  47f0abfa    bl       #0x101cec28
0x101876d2  0327        movs     r7, #3
0x101876d4  354d        ldr      r5, [pc, #0xd4]
0x101876d6  dff8e480    ldr.w    r8, [pc, #0xe4]
0x101876da  dff8e490    ldr.w    sb, [pc, #0xe4]
0x101876de  f278        ldrb     r2, [r6, #3]
0x101876e0  b378        ldrb     r3, [r6, #2]
0x101876e2  43ea0223    orr.w    r3, r3, r2, lsl #8
0x101876e6  aa89        ldrh     r2, [r5, #0xc]
0x101876e8  1342        tst      r3, r2
0x101876ea  0ed0        beq      #0x1018770a
0x101876ec  2978        ldrb     r1, [r5]
0x101876ee  1429        cmp      r1, #0x14
0x101876f0  0bd0        beq      #0x1018770a
0x101876f2  2046        mov      r0, r4
0x101876f4  47f080fb    bl       #0x101cedf8
0x101876f8  38b1        cbz      r0, #0x1018770a
0x101876fa  2b78        ldrb     r3, [r5]
0x101876fc  0022        movs     r2, #0
0x101876fe  0093        str      r3, [sp]
0x10187700  4146        mov      r1, r8
0x10187702  4846        mov      r0, sb
0x10187704  237f        ldrb     r3, [r4, #0x1c]
0x10187706  46f0b7ff    bl       #0x101ce678
0x1018770a  013f        subs     r7, #1
0x1018770c  05f11805    add.w    r5, r5, #0x18
0x10187710  e5d1        bne      #0x101876de
0x10187712  637f        ldrb     r3, [r4, #0x1d]
0x10187714  0020        movs     r0, #0
0x10187716  43f00203    orr      r3, r3, #2
0x1018771a  6377        strb     r3, [r4, #0x1d]
0x1018771c  d0e7        b        #0x101876c0
0x1018771e  002d        cmp      r5, #0
0x10187720  f7d1        bne      #0x10187712
0x10187722  234f        ldr      r7, [pc, #0x8c]
0x10187724  ba78        ldrb     r2, [r7, #2]
0x10187726  fb78        ldrb     r3, [r7, #3]
0x10187728  52ea0322    orrs.w   r2, r2, r3, lsl #8
0x1018772c  02d1        bne      #0x10187734
0x1018772e  1d49        ldr      r1, [pc, #0x74]
0x10187730  2048        ldr      r0, [pc, #0x80]
0x10187732  c1e7        b        #0x101876b8
0x10187734  4ff00108    mov.w    r8, #1
0x10187738  1f4e        ldr      r6, [pc, #0x7c]
0x1018773a  dff88090    ldr.w    sb, [pc, #0x80]
0x1018773e  dff884a0    ldr.w    sl, [pc, #0x84]
0x10187742  fa78        ldrb     r2, [r7, #3]
0x10187744  bb78        ldrb     r3, [r7, #2]
0x10187746  43ea0223    orr.w    r3, r3, r2, lsl #8
0x1018774a  3288        ldrh     r2, [r6]
0x1018774c  1342        tst      r3, r2
0x1018774e  10d0        beq      #0x10187772
0x10187750  16f80c1c    ldrb     r1, [r6, #-0xc]
0x10187754  1429        cmp      r1, #0x14
0x10187756  0cd0        beq      #0x10187772
0x10187758  2046        mov      r0, r4
0x1018775a  47f04dfb    bl       #0x101cedf8
0x1018775e  16f80c1c    ldrb     r1, [r6, #-0xc]
0x10187762  60b1        cbz      r0, #0x1018777e
0x10187764  0091        str      r1, [sp]
0x10187766  0022        movs     r2, #0
0x10187768  4946        mov      r1, sb
0x1018776a  5046        mov      r0, sl
0x1018776c  237f        ldrb     r3, [r4, #0x1c]
0x1018776e  46f083ff    bl       #0x101ce678
0x10187772  0135        adds     r5, #1
0x10187774  042d        cmp      r5, #4
0x10187776  06f11806    add.w    r6, r6, #0x18
0x1018777a  e2d1        bne      #0x10187742
0x1018777c  c9e7        b        #0x10187712
0x1018777e  0929        cmp      r1, #9
0x10187780  f7d1        bne      #0x10187772
0x10187782  1b22        movs     r2, #0x1b
0x10187784  0df10a03    add.w    r3, sp, #0xa
0x10187788  adf80a80    strh.w   r8, [sp, #0xa]
0x1018778c  46f0c0fd    bl       #0x101ce310
0x10187790  efe7        b        #0x10187772
0x10187792  04b0        add      sp, #0x10
0x10187794  bde8f087    pop.w    {r4, r5, r6, r7, r8, sb, sl, pc}
0x10187798  0c1f        subs     r4, r1, #4
0x1018779a  0020        movs     r0, #0
0x1018779c  023f        subs     r7, #2
0x1018779e  2b00        movs     r3, r5
0x101877a0  cc3f        subs     r7, #0xcc
0x101877a2  2b00        movs     r3, r5
0x101877a4  10f40100    ands     r0, r0, #0x810000
0x101877a8  0750        str      r7, [r0, r0]
