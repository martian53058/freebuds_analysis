0x10095424  2de9f04f    push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0x10095428  904b        ldr      r3, [pc, #0x240]
0x1009542a  99b0        sub      sp, #0x64
0x1009542c  0220        movs     r0, #2
0x1009542e  1b68        ldr      r3, [r3]
0x10095430  1793        str      r3, [sp, #0x5c]
0x10095432  4ff00003    mov.w    r3, #0
0x10095436  0af057ff    bl       #0x100a02e8
0x1009543a  20b1        cbz      r0, #0x10095446
0x1009543c  0222        movs     r2, #2
0x1009543e  8c49        ldr      r1, [pc, #0x230]
0x10095440  8c48        ldr      r0, [pc, #0x230]
0x10095442  04f057f8    bl       #0x100994f4
0x10095446  0222        movs     r2, #2
0x10095448  8b49        ldr      r1, [pc, #0x22c]
0x1009544a  8c48        ldr      r0, [pc, #0x230]
0x1009544c  04f052f8    bl       #0x100994f4
0x10095450  0023        movs     r3, #0
0x10095452  8b48        ldr      r0, [pc, #0x22c]
0x10095454  1a46        mov      r2, r3
0x10095456  1946        mov      r1, r3
0x10095458  20f002f8    bl       #0x100b5460
0x1009545c  894b        ldr      r3, [pc, #0x224]
0x1009545e  1860        str      r0, [r3]
0x10095460  48b9        cbnz     r0, #0x10095476
0x10095462  8949        ldr      r1, [pc, #0x224]
0x10095464  8948        ldr      r0, [pc, #0x224]
0x10095466  0222        movs     r2, #2
0x10095468  04f044f8    bl       #0x100994f4
0x1009546c  40f25731    movw     r1, #0x357
0x10095470  0c20        movs     r0, #0xc
0x10095472  06f09dfe    bl       #0x1009c1b0
0x10095476  8649        ldr      r1, [pc, #0x218]
0x10095478  0920        movs     r0, #9
0x1009547a  05f059fb    bl       #0x1009ab30
0x1009547e  0821        movs     r1, #8
0x10095480  0022        movs     r2, #0
0x10095482  0846        mov      r0, r1
0x10095484  20f076fa    bl       #0x100b5974
0x10095488  824b        ldr      r3, [pc, #0x208]
0x1009548a  1860        str      r0, [r3]
0x1009548c  40b9        cbnz     r0, #0x100954a0
0x1009548e  40f25e33    movw     r3, #0x35e
0x10095492  0222        movs     r2, #2
0x10095494  0093        str      r3, [sp]
0x10095496  8049        ldr      r1, [pc, #0x200]
0x10095498  804b        ldr      r3, [pc, #0x200]
0x1009549a  8148        ldr      r0, [pc, #0x204]
0x1009549c  04f02af8    bl       #0x100994f4
0x100954a0  0120        movs     r0, #1
0x100954a2  8049        ldr      r1, [pc, #0x200]
0x100954a4  04f0fefe    bl       #0x1009a2a4
0x100954a8  dff828a2    ldr.w    sl, [pc, #0x228]
0x100954ac  dff82882    ldr.w    r8, [pc, #0x228]
0x100954b0  4ff0ff32    mov.w    r2, #-1
0x100954b4  0220        movs     r0, #2
0x100954b6  05a9        add      r1, sp, #0x14
0x100954b8  0af040ff    bl       #0x100a033c
0x100954bc  0646        mov      r6, r0
0x100954be  0028        cmp      r0, #0
0x100954c0  f6d1        bne      #0x100954b0
0x100954c2  0420        movs     r0, #4
0x100954c4  30f0b6fa    bl       #0x100c5a34
0x100954c8  069c        ldr      r4, [sp, #0x18]
0x100954ca  2af023f9    bl       #0x100bf714
0x100954ce  0328        cmp      r0, #3
0x100954d0  069d        ldr      r5, [sp, #0x18]
0x100954d2  43d1        bne      #0x1009555c
0x100954d4  2378        ldrb     r3, [r4]
0x100954d6  5a2b        cmp      r3, #0x5a
0x100954d8  40d1        bne      #0x1009555c
0x100954da  059f        ldr      r7, [sp, #0x14]
0x100954dc  7248        ldr      r0, [pc, #0x1c8]
0x100954de  0123        movs     r3, #1
0x100954e0  0222        movs     r2, #2
0x100954e2  7249        ldr      r1, [pc, #0x1c8]
0x100954e4  0097        str      r7, [sp]
0x100954e6  04f005f8    bl       #0x100994f4
0x100954ea  3046        mov      r0, r6
0x100954ec  704c        ldr      r4, [pc, #0x1c0]
0x100954ee  dff8ec91    ldr.w    sb, [pc, #0x1ec]
0x100954f2  daf80030    ldr.w    r3, [sl]
0x100954f6  9e42        cmp      r6, r3
0x100954f8  0fd3        blo      #0x1009551a
0x100954fa  28b9        cbnz     r0, #0x10095508
0x100954fc  0123        movs     r3, #1
0x100954fe  0222        movs     r2, #2
0x10095500  4146        mov      r1, r8
0x10095502  6c48        ldr      r0, [pc, #0x1b0]
0x10095504  03f0f6ff    bl       #0x100994f4
0x10095508  0698        ldr      r0, [sp, #0x18]
0x1009550a  2af0c7f8    bl       #0x100bf69c
0x1009550e  0023        movs     r3, #0
0x10095510  0420        movs     r0, #4
0x10095512  0693        str      r3, [sp, #0x18]
0x10095514  30f0a6fa    bl       #0x100c5a64
0x10095518  cae7        b        #0x100954b0
0x1009551a  54f80c3b    ldr      r3, [r4], #0xc
0x1009551e  012b        cmp      r3, #1
0x10095520  12d1        bne      #0x10095548
0x10095522  03f02dff    bl       #0x10099380
0x10095526  0128        cmp      r0, #1
0x10095528  05d1        bne      #0x10095536
0x1009552a  564b        ldr      r3, [pc, #0x158]
0x1009552c  40f6b831    movw     r1, #0xbb8
0x10095530  1868        ldr      r0, [r3]
0x10095532  20f013f8    bl       #0x100b555c
0x10095536  54f8083c    ldr      r3, [r4, #-0x8]
0x1009553a  3bb1        cbz      r3, #0x1009554c
0x1009553c  3a46        mov      r2, r7
0x1009553e  2946        mov      r1, r5
0x10095540  54f8040c    ldr      r0, [r4, #-0x4]
0x10095544  9847        blx      r3
0x10095546  0120        movs     r0, #1
0x10095548  0136        adds     r6, #1
0x1009554a  d2e7        b        #0x100954f2
0x1009554c  0222        movs     r2, #2
0x1009554e  4146        mov      r1, r8
0x10095550  4846        mov      r0, sb
0x10095552  54f80c3c    ldr      r3, [r4, #-0xc]
0x10095556  03f0cdff    bl       #0x100994f4
0x1009555a  f4e7        b        #0x10095546
0x1009555c  2c78        ldrb     r4, [r5]
0x1009555e  34b9        cbnz     r4, #0x1009556e
0x10095560  554b        ldr      r3, [pc, #0x154]
0x10095562  1b78        ldrb     r3, [r3]
0x10095564  1bb1        cbz      r3, #0x1009556e
0x10095566  554a        ldr      r2, [pc, #0x154]
0x10095568  1368        ldr      r3, [r2]
0x1009556a  0133        adds     r3, #1
0x1009556c  1360        str      r3, [r2]
0x1009556e  0023        movs     r3, #0
0x10095570  9946        mov      sb, r3
0x10095572  4f4e        ldr      r6, [pc, #0x13c]
0x10095574  0393        str      r3, [sp, #0xc]
0x10095576  daf80030    ldr.w    r3, [sl]
0x1009557a  9945        cmp      sb, r3
0x1009557c  07d3        blo      #0x1009558e
0x1009557e  039b        ldr      r3, [sp, #0xc]
0x10095580  002b        cmp      r3, #0
0x10095582  c1d1        bne      #0x10095508
0x10095584  2346        mov      r3, r4
0x10095586  0222        movs     r2, #2
0x10095588  4146        mov      r1, r8
0x1009558a  4d48        ldr      r0, [pc, #0x134]
0x1009558c  bae7        b        #0x10095504
0x1009558e  56f80c3b    ldr      r3, [r6], #0xc
0x10095592  9c42        cmp      r4, r3
0x10095594  56d1        bne      #0x10095644
0x10095596  af78        ldrb     r7, [r5, #2]
0x10095598  00f078ff    bl       #0x1009648c
0x1009559c  042c        cmp      r4, #4
0x1009559e  54d0        beq      #0x1009564a
0x100955a0  20d8        bhi      #0x100955e4
0x100955a2  032c        cmp      r4, #3
0x100955a4  22d0        beq      #0x100955ec
0x100955a6  ab78        ldrb     r3, [r5, #2]
0x100955a8  423b        subs     r3, #0x42
0x100955aa  012b        cmp      r3, #1
0x100955ac  0ed8        bhi      #0x100955cc
0x100955ae  eb78        ldrb     r3, [r5, #3]
0x100955b0  4c2b        cmp      r3, #0x4c
0x100955b2  01d0        beq      #0x100955b8
0x100955b4  522b        cmp      r3, #0x52
0x100955b6  09d1        bne      #0x100955cc
0x100955b8  03f0e2fe    bl       #0x10099380
0x100955bc  0128        cmp      r0, #1
0x100955be  05d1        bne      #0x100955cc
0x100955c0  304b        ldr      r3, [pc, #0xc0]
0x100955c2  40f6b831    movw     r1, #0xbb8
0x100955c6  1868        ldr      r0, [r3]
0x100955c8  1ff0c8ff    bl       #0x100b555c
0x100955cc  56f8083c    ldr      r3, [r6, #-0x8]
0x100955d0  002b        cmp      r3, #0
0x100955d2  43d0        beq      #0x1009565c
0x100955d4  059a        ldr      r2, [sp, #0x14]
0x100955d6  0699        ldr      r1, [sp, #0x18]
0x100955d8  56f8040c    ldr      r0, [r6, #-0x4]
0x100955dc  9847        blx      r3
0x100955de  0123        movs     r3, #1
0x100955e0  0393        str      r3, [sp, #0xc]
0x100955e2  2fe0        b        #0x10095644
0x100955e4  a4f10803    sub.w    r3, r4, #8
0x100955e8  012b        cmp      r3, #1
0x100955ea  dcd8        bhi      #0x100955a6
0x100955ec  2346        mov      r3, r4
0x100955ee  0222        movs     r2, #2
0x100955f0  3449        ldr      r1, [pc, #0xd0]
0x100955f2  3548        ldr      r0, [pc, #0xd4]
0x100955f4  03f07eff    bl       #0x100994f4
0x100955f8  3448        ldr      r0, [pc, #0xd0]
0x100955fa  26f0c3fb    bl       #0x100bbd84
0x100955fe  4023        movs     r3, #0x40
0x10095600  0746        mov      r7, r0
0x10095602  1946        mov      r1, r3
0x10095604  0022        movs     r2, #0
0x10095606  07a8        add      r0, sp, #0x1c
0x10095608  29f0adfa    bl       #0x100beb66
0x1009560c  0023        movs     r3, #0
0x1009560e  4ff0010b    mov.w    fp, #1
0x10095612  8df81c30    strb.w   r3, [sp, #0x1c]
0x10095616  ab78        ldrb     r3, [r5, #2]
0x10095618  3a21        movs     r1, #0x3a
0x1009561a  8df81e30    strb.w   r3, [sp, #0x1e]
0x1009561e  eb78        ldrb     r3, [r5, #3]
0x10095620  2a4a        ldr      r2, [pc, #0xa8]
0x10095622  8df81f30    strb.w   r3, [sp, #0x1f]
0x10095626  0df12200    add.w    r0, sp, #0x22
0x1009562a  3b46        mov      r3, r7
0x1009562c  8df81db0    strb.w   fp, [sp, #0x1d]
0x10095630  adf82070    strh.w   r7, [sp, #0x20]
0x10095634  29f00ffa    bl       #0x100bea56
0x10095638  20b9        cbnz     r0, #0x10095644
0x1009563a  5a46        mov      r2, fp
0x1009563c  b91d        adds     r1, r7, #6
0x1009563e  07a8        add      r0, sp, #0x1c
0x10095640  fff73efe    bl       #0x100952c0
