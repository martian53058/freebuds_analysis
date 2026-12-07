0x101885c4  2de9f047    push.w   {r4, r5, r6, r7, r8, sb, sl, lr}
0x101885c8  924b        ldr      r3, [pc, #0x248]
0x101885ca  90b0        sub      sp, #0x40
0x101885cc  1b68        ldr      r3, [r3]
0x101885ce  0f93        str      r3, [sp, #0x3c]
0x101885d0  4ff00003    mov.w    r3, #0
0x101885d4  45f0d8ff    bl       #0x101ce588
0x101885d8  02f006f9    bl       #0x1018a7e8
0x101885dc  8e4f        ldr      r7, [pc, #0x238]
0x101885de  4ff0ff32    mov.w    r2, #-1
0x101885e2  0f20        movs     r0, #0xf
0x101885e4  04a9        add      r1, sp, #0x10
0x101885e6  46f027f8    bl       #0x101ce638
0x101885ea  0446        mov      r4, r0
0x101885ec  0028        cmp      r0, #0
0x101885ee  f6d1        bne      #0x101885de
0x101885f0  1520        movs     r0, #0x15
0x101885f2  46f0c1f9    bl       #0x101ce978
0x101885f6  46f017fa    bl       #0x101cea28
0x101885fa  9df81030    ldrb.w   r3, [sp, #0x10]
0x101885fe  0546        mov      r5, r0
0x10188600  0e46        mov      r6, r1
0x10188602  002b        cmp      r3, #0
0x10188604  40f0ff80    bne.w    #0x10188806
0x10188608  0c9c        ldr      r4, [sp, #0x30]
0x1018860a  94f85200    ldrb.w   r0, [r4, #0x52]
0x1018860e  46f007f9    bl       #0x101ce820
0x10188612  0246        mov      r2, r0
0x10188614  f0b9        cbnz     r0, #0x10188654
0x10188616  94f85230    ldrb.w   r3, [r4, #0x52]
0x1018861a  8049        ldr      r1, [pc, #0x200]
0x1018861c  8048        ldr      r0, [pc, #0x200]
0x1018861e  46f02bf8    bl       #0x101ce678
0x10188622  46f001fa    bl       #0x101cea28
0x10188626  401b        subs     r0, r0, r5
0x10188628  61eb0601    sbc.w    r1, r1, r6
0x1018862c  2928        cmp      r0, #0x29
0x1018862e  71f10003    sbcs     r3, r1, #0
0x10188632  0bd3        blo      #0x1018864c
0x10188634  9df81030    ldrb.w   r3, [sp, #0x10]
0x10188638  0022        movs     r2, #0
0x1018863a  0393        str      r3, [sp, #0xc]
0x1018863c  059b        ldr      r3, [sp, #0x14]
0x1018863e  1b7f        ldrb     r3, [r3, #0x1c]
0x10188640  8de80b00    stm.w    sp, {r0, r1, r3}
0x10188644  7749        ldr      r1, [pc, #0x1dc]
0x10188646  7848        ldr      r0, [pc, #0x1e0]
0x10188648  46f016f8    bl       #0x101ce678
0x1018864c  1520        movs     r0, #0x15
0x1018864e  45f04bff    bl       #0x101ce4e8
0x10188652  c4e7        b        #0x101885de
0x10188654  3a78        ldrb     r2, [r7]
0x10188656  0c9b        ldr      r3, [sp, #0x30]
0x10188658  012a        cmp      r2, #1
0x1018865a  93f85230    ldrb.w   r3, [r3, #0x52]
0x1018865e  19d1        bne      #0x10188694
0x10188660  724a        ldr      r2, [pc, #0x1c8]
0x10188662  52f82320    ldr.w    r2, [r2, r3, lsl #2]
0x10188666  e2b9        cbnz     r2, #0x101886a2
0x10188668  7149        ldr      r1, [pc, #0x1c4]
0x1018866a  7248        ldr      r0, [pc, #0x1c8]
0x1018866c  46f004f8    bl       #0x101ce678
0x10188670  714b        ldr      r3, [pc, #0x1c4]
0x10188672  94f85220    ldrb.w   r2, [r4, #0x52]
0x10188676  1b78        ldrb     r3, [r3]
0x10188678  9342        cmp      r3, r2
0x1018867a  d2d1        bne      #0x10188622
0x1018867c  3a78        ldrb     r2, [r7]
0x1018867e  9ab1        cbz      r2, #0x101886a8
0x10188680  012a        cmp      r2, #1
0x10188682  ced1        bne      #0x10188622
0x10188684  022b        cmp      r3, #2
0x10188686  40f0b380    bne.w    #0x101887f0
0x1018868a  fff707ff    bl       #0x1018849c
0x1018868e  fef7f3fe    bl       #0x10187478
0x10188692  c6e7        b        #0x10188622
0x10188694  694a        ldr      r2, [pc, #0x1a4]
0x10188696  52f82320    ldr.w    r2, [r2, r3, lsl #2]
0x1018869a  12b9        cbnz     r2, #0x101886a2
0x1018869c  6449        ldr      r1, [pc, #0x190]
0x1018869e  6848        ldr      r0, [pc, #0x1a0]
0x101886a0  e4e7        b        #0x1018866c
0x101886a2  04a8        add      r0, sp, #0x10
0x101886a4  9047        blx      r2
0x101886a6  e3e7        b        #0x10188670
0x101886a8  664c        ldr      r4, [pc, #0x198]
0x101886aa  0220        movs     r0, #2
0x101886ac  04f10c01    add.w    r1, r4, #0xc
0x101886b0  46f0c2fa    bl       #0x101cec38
0x101886b4  0320        movs     r0, #3
0x101886b6  04f10e01    add.w    r1, r4, #0xe
0x101886ba  46f0bdfa    bl       #0x101cec38
0x101886be  0420        movs     r0, #4
0x101886c0  04f11001    add.w    r1, r4, #0x10
0x101886c4  46f0b8fa    bl       #0x101cec38
0x101886c8  04f11201    add.w    r1, r4, #0x12
0x101886cc  0820        movs     r0, #8
0x101886ce  46f0b3fa    bl       #0x101cec38
0x101886d2  46f0edf8    bl       #0x101ce8b0
0x101886d6  2075        strb     r0, [r4, #0x14]
0x101886d8  46f0def8    bl       #0x101ce898
0x101886dc  e075        strb     r0, [r4, #0x17]
0x101886de  46f0a3f9    bl       #0x101cea28
0x101886e2  c0f30723    ubfx     r3, r0, #8, #8
0x101886e6  dff89881    ldr.w    r8, [pc, #0x198]
0x101886ea  6371        strb     r3, [r4, #5]
0x101886ec  c0f30743    ubfx     r3, r0, #0x10, #8
0x101886f0  a371        strb     r3, [r4, #6]
0x101886f2  030e        lsrs     r3, r0, #0x18
0x101886f4  e371        strb     r3, [r4, #7]
0x101886f6  d8f80030    ldr.w    r3, [r8]
0x101886fa  2071        strb     r0, [r4, #4]
0x101886fc  5a1c        adds     r2, r3, #1
0x101886fe  c8f80020    str.w    r2, [r8]
0x10188702  c3f30722    ubfx     r2, r3, #8, #8
0x10188706  2372        strb     r3, [r4, #8]
0x10188708  6272        strb     r2, [r4, #9]
0x1018870a  c3f30742    ubfx     r2, r3, #0x10, #8
0x1018870e  1b0e        lsrs     r3, r3, #0x18
0x10188710  a272        strb     r2, [r4, #0xa]
0x10188712  e372        strb     r3, [r4, #0xb]
0x10188714  cef770f8    bl       #0x101567f8
0x10188718  dff86891    ldr.w    sb, [pc, #0x168]
0x1018871c  4278        ldrb     r2, [r0, #1]
0x1018871e  99f80030    ldrb.w   r3, [sb]
0x10188722  dff864a1    ldr.w    sl, [pc, #0x164]
0x10188726  9a42        cmp      r2, r3
0x10188728  07d0        beq      #0x1018873a
0x1018872a  0a23        movs     r3, #0xa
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
