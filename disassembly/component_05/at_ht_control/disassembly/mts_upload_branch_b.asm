0x1018872c  aaf80030    strh.w   r3, [sl]
0x10188730  cef762f8    bl       #0x101567f8
0x10188734  4378        ldrb     r3, [r0, #1]
0x10188736  89f80030    strb.w   r3, [sb]
0x1018873a  baf80090    ldrh.w   sb, [sl]
0x1018873e  b9f1000f    cmp.w    sb, #0
0x10188742  50d1        bne      #0x101887e6
0x10188744  cef758f8    bl       #0x101567f8
0x10188748  3f4b        ldr      r3, [pc, #0xfc]
0x1018874a  4278        ldrb     r2, [r0, #1]
0x1018874c  1b88        ldrh     r3, [r3]
0x1018874e  6375        strb     r3, [r4, #0x15]
0x10188750  7abb        cbnz     r2, #0x101887b2
0x10188752  0120        movs     r0, #1
0x10188754  3d4b        ldr      r3, [pc, #0xf4]
0x10188756  a075        strb     r0, [r4, #0x16]
0x10188758  1b88        ldrh     r3, [r3]
0x1018875a  2bbb        cbnz     r3, #0x101887a8
0x1018875c  fff794fd    bl       #0x10188288
0x10188760  6423        movs     r3, #0x64
0x10188762  d8f80020    ldr.w    r2, [r8]
0x10188766  b2fbf3f1    udiv     r1, r2, r3
0x1018876a  03fb1122    mls      r2, r3, r1, r2
0x1018876e  bab9        cbnz     r2, #0x101887a0
0x10188770  3749        ldr      r1, [pc, #0xdc]
0x10188772  3848        ldr      r0, [pc, #0xe0]
0x10188774  45f080ff    bl       #0x101ce678
0x10188778  6423        movs     r3, #0x64
0x1018877a  d8f80020    ldr.w    r2, [r8]
0x1018877e  b2fbf3f1    udiv     r1, r2, r3
0x10188782  03fb1122    mls      r2, r3, r1, r2
0x10188786  5ab9        cbnz     r2, #0x101887a0
0x10188788  334b        ldr      r3, [pc, #0xcc]
0x1018878a  2649        ldr      r1, [pc, #0x98]
0x1018878c  1b68        ldr      r3, [r3]
0x1018878e  3348        ldr      r0, [pc, #0xcc]
0x10188790  0193        str      r3, [sp, #4]
0x10188792  334b        ldr      r3, [pc, #0xcc]
0x10188794  1b68        ldr      r3, [r3]
0x10188796  0093        str      r3, [sp]
0x10188798  324b        ldr      r3, [pc, #0xc8]
0x1018879a  1b68        ldr      r3, [r3]
0x1018879c  45f06cff    bl       #0x101ce678
0x101887a0  0022        movs     r2, #0
0x101887a2  314b        ldr      r3, [pc, #0xc4]
0x101887a4  1a70        strb     r2, [r3]
0x101887a6  3ce7        b        #0x10188622
0x101887a8  f121        movs     r1, #0xf1
0x101887aa  2648        ldr      r0, [pc, #0x98]
0x101887ac  fff7d2f8    bl       #0x10187954
0x101887b0  d6e7        b        #0x10188760
0x101887b2  4ff0020a    mov.w    sl, #2
0x101887b6  4a46        mov      r2, sb
0x101887b8  d8f80030    ldr.w    r3, [r8]
0x101887bc  1c49        ldr      r1, [pc, #0x70]
0x101887be  2b48        ldr      r0, [pc, #0xac]
0x101887c0  84f816a0    strb.w   sl, [r4, #0x16]
0x101887c4  45f058ff    bl       #0x101ce678
0x101887c8  5046        mov      r0, sl
0x101887ca  fff75dfd    bl       #0x10188288
0x101887ce  6423        movs     r3, #0x64
0x101887d0  d8f80020    ldr.w    r2, [r8]
0x101887d4  b2fbf3f1    udiv     r1, r2, r3
0x101887d8  03fb1122    mls      r2, r3, r1, r2
