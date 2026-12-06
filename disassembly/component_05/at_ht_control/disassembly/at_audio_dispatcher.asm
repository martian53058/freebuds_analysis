0x101ab168  2de9f04f    push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0x101ab16c  a54b        ldr      r3, [pc, #0x294]
0x101ab16e  8bb0        sub      sp, #0x2c
0x101ab170  1b68        ldr      r3, [r3]
0x101ab172  0993        str      r3, [sp, #0x24]
0x101ab174  4ff00003    mov.w    r3, #0
0x101ab178  0023        movs     r3, #0
0x101ab17a  0746        mov      r7, r0
0x101ab17c  0793        str      r3, [sp, #0x1c]
0x101ab17e  23f0b7fb    bl       #0x101ce8f0
0x101ab182  431c        adds     r3, r0, #1
0x101ab184  0ed1        bne      #0x101ab1a4
0x101ab186  a048        ldr      r0, [pc, #0x280]
0x101ab188  00f0bef9    bl       #0x101ab508
0x101ab18c  4ff0ff35    mov.w    r5, #-1
0x101ab190  9c4b        ldr      r3, [pc, #0x270]
0x101ab192  1a68        ldr      r2, [r3]
0x101ab194  099b        ldr      r3, [sp, #0x24]
0x101ab196  5a40        eors     r2, r3
0x101ab198  4ff00003    mov.w    r3, #0
0x101ab19c  00f02d81    beq.w    #0x101ab3fa
0x101ab1a0  23f042fd    bl       #0x101cec28
0x101ab1a4  1846        mov      r0, r3
0x101ab1a6  0593        str      r3, [sp, #0x14]
0x101ab1a8  23f07af9    bl       #0x101ce4a0
0x101ab1ac  059b        ldr      r3, [sp, #0x14]
0x101ab1ae  8046        mov      r8, r0
0x101ab1b0  08b9        cbnz     r0, #0x101ab1b6
0x101ab1b2  9648        ldr      r0, [pc, #0x258]
0x101ab1b4  e8e7        b        #0x101ab188
0x101ab1b6  1946        mov      r1, r3
0x101ab1b8  3a46        mov      r2, r7
0x101ab1ba  23f075fa    bl       #0x101ce6a8
0x101ab1be  0346        mov      r3, r0
0x101ab1c0  30b1        cbz      r0, #0x101ab1d0
0x101ab1c2  9348        ldr      r0, [pc, #0x24c]
0x101ab1c4  00f0a0f9    bl       #0x101ab508
0x101ab1c8  4046        mov      r0, r8
0x101ab1ca  23f0c5fb    bl       #0x101ce958
0x101ab1ce  dde7        b        #0x101ab18c
0x101ab1d0  9ab2        uxth     r2, r3
0x101ab1d2  08eb0200    add.w    r0, r8, r2
0x101ab1d6  18f90220    ldrsb.w  r2, [r8, r2]
0x101ab1da  0133        adds     r3, #1
0x101ab1dc  202a        cmp      r2, #0x20
0x101ab1de  f7d0        beq      #0x101ab1d0
0x101ab1e0  8c49        ldr      r1, [pc, #0x230]
0x101ab1e2  07aa        add      r2, sp, #0x1c
0x101ab1e4  23f010f9    bl       #0x101ce408
0x101ab1e8  8b49        ldr      r1, [pc, #0x22c]
0x101ab1ea  07aa        add      r2, sp, #0x1c
0x101ab1ec  23f00cf9    bl       #0x101ce408
0x101ab1f0  8949        ldr      r1, [pc, #0x224]
0x101ab1f2  8246        mov      sl, r0
0x101ab1f4  07aa        add      r2, sp, #0x1c
0x101ab1f6  0020        movs     r0, #0
0x101ab1f8  23f006f9    bl       #0x101ce408
0x101ab1fc  8346        mov      fp, r0
0x101ab1fe  baf1000f    cmp.w    sl, #0
0x101ab202  04d1        bne      #0x101ab20e
0x101ab204  4146        mov      r1, r8
0x101ab206  8548        ldr      r0, [pc, #0x214]
0x101ab208  00f07ef9    bl       #0x101ab508
0x101ab20c  dce7        b        #0x101ab1c8
0x101ab20e  0028        cmp      r0, #0
0x101ab210  f8d0        beq      #0x101ab204
0x101ab212  834d        ldr      r5, [pc, #0x20c]
0x101ab214  2c68        ldr      r4, [r5]
0x101ab216  ac42        cmp      r4, r5
0x101ab218  f4d0        beq      #0x101ab204
0x101ab21a  0c3c        subs     r4, #0xc
0x101ab21c  04f10c03    add.w    r3, r4, #0xc
0x101ab220  9d42        cmp      r5, r3
0x101ab222  efd0        beq      #0x101ab204
0x101ab224  5146        mov      r1, sl
0x101ab226  2068        ldr      r0, [r4]
0x101ab228  23f0d2f8    bl       #0x101ce3d0
0x101ab22c  0028        cmp      r0, #0
0x101ab22e  46d1        bne      #0x101ab2be
0x101ab230  6368        ldr      r3, [r4, #4]
0x101ab232  002b        cmp      r3, #0
0x101ab234  e6d0        beq      #0x101ab204
0x101ab236  0646        mov      r6, r0
0x101ab238  0c22        movs     r2, #0xc
0x101ab23a  2389        ldrh     r3, [r4, #8]
0x101ab23c  9e42        cmp      r6, r3
0x101ab23e  e1d2        bhs      #0x101ab204
0x101ab240  02fb06f3    mul      r3, r2, r6
0x101ab244  6168        ldr      r1, [r4, #4]
0x101ab246  c858        ldr      r0, [r1, r3]
0x101ab248  01eb0309    add.w    sb, r1, r3
0x101ab24c  0028        cmp      r0, #0
0x101ab24e  34d0        beq      #0x101ab2ba
0x101ab250  5946        mov      r1, fp
0x101ab252  23f0bdf8    bl       #0x101ce3d0
0x101ab256  0c22        movs     r2, #0xc
0x101ab258  0546        mov      r5, r0
0x101ab25a  70bb        cbnz     r0, #0x101ab2ba
0x101ab25c  d9f80030    ldr.w    r3, [sb]
0x101ab260  7049        ldr      r1, [pc, #0x1c0]
0x101ab262  0093        str      r3, [sp]
0x101ab264  0522        movs     r2, #5
0x101ab266  2368        ldr      r3, [r4]
0x101ab268  6f48        ldr      r0, [pc, #0x1bc]
0x101ab26a  23f005fa    bl       #0x101ce678
0x101ab26e  99f80410    ldrb.w   r1, [sb, #4]
0x101ab272  0129        cmp      r1, #1
0x101ab274  40f0a980    bne.w    #0x101ab3ca
0x101ab278  6749        ldr      r1, [pc, #0x19c]
0x101ab27a  08aa        add      r2, sp, #0x20
0x101ab27c  3846        mov      r0, r7
0x101ab27e  0895        str      r5, [sp, #0x20]
0x101ab280  23f0c2f8    bl       #0x101ce408
0x101ab284  2846        mov      r0, r5
0x101ab286  6449        ldr      r1, [pc, #0x190]
0x101ab288  08aa        add      r2, sp, #0x20
0x101ab28a  23f0bdf8    bl       #0x101ce408
0x101ab28e  089e        ldr      r6, [sp, #0x20]
0x101ab290  3488        ldrh     r4, [r6]
0x101ab292  b4f5e17f    cmp.w    r4, #0x1c2
0x101ab296  65d9        bls      #0x101ab364
0x101ab298  b6f802a0    ldrh.w   sl, [r6, #2]
0x101ab29c  634f        ldr      r7, [pc, #0x18c]
0x101ab29e  baf1000f    cmp.w    sl, #0
0x101ab2a2  05d1        bne      #0x101ab2b0
0x101ab2a4  3868        ldr      r0, [r7]
0x101ab2a6  60b9        cbnz     r0, #0x101ab2c2
0x101ab2a8  2046        mov      r0, r4
0x101ab2aa  23f0f9f8    bl       #0x101ce4a0
0x101ab2ae  3860        str      r0, [r7]
0x101ab2b0  3868        ldr      r0, [r7]
0x101ab2b2  48b9        cbnz     r0, #0x101ab2c8
0x101ab2b4  2146        mov      r1, r4
0x101ab2b6  5e48        ldr      r0, [pc, #0x178]
0x101ab2b8  19e0        b        #0x101ab2ee
0x101ab2ba  0136        adds     r6, #1
0x101ab2bc  bde7        b        #0x101ab23a
0x101ab2be  e468        ldr      r4, [r4, #0xc]
0x101ab2c0  abe7        b        #0x101ab21a
0x101ab2c2  23f049fb    bl       #0x101ce958
0x101ab2c6  efe7        b        #0x101ab2a8
0x101ab2c8  b6f804b0    ldrh.w   fp, [r6, #4]
0x101ab2cc  b21d        adds     r2, r6, #6
0x101ab2ce  5b46        mov      r3, fp
0x101ab2d0  5946        mov      r1, fp
0x101ab2d2  5044        add      r0, sl
0x101ab2d4  0592        str      r2, [sp, #0x14]
0x101ab2d6  23f0e7f9    bl       #0x101ce6a8
0x101ab2da  059a        ldr      r2, [sp, #0x14]
0x101ab2dc  0646        mov      r6, r0
0x101ab2de  48b1        cbz      r0, #0x101ab2f4
0x101ab2e0  3868        ldr      r0, [r7]
0x101ab2e2  23f039fb    bl       #0x101ce958
0x101ab2e6  0023        movs     r3, #0
0x101ab2e8  5946        mov      r1, fp
0x101ab2ea  5248        ldr      r0, [pc, #0x148]
0x101ab2ec  3b60        str      r3, [r7]
0x101ab2ee  00f00bf9    bl       #0x101ab508
0x101ab2f2  13e0        b        #0x101ab31c
0x101ab2f4  3968        ldr      r1, [r7]
0x101ab2f6  32f80b30    ldrh.w   r3, [r2, fp]
0x101ab2fa  5144        add      r1, sl
0x101ab2fc  5a46        mov      r2, fp
0x101ab2fe  0593        str      r3, [sp, #0x14]
0x101ab300  23f0a2f8    bl       #0x101ce448
0x101ab304  059b        ldr      r3, [sp, #0x14]
0x101ab306  0246        mov      r2, r0
0x101ab308  8342        cmp      r3, r0
0x101ab30a  0bd0        beq      #0x101ab324
0x101ab30c  1946        mov      r1, r3
0x101ab30e  4a48        ldr      r0, [pc, #0x128]
0x101ab310  00f0faf8    bl       #0x101ab508
0x101ab314  3868        ldr      r0, [r7]
0x101ab316  23f01ffb    bl       #0x101ce958
0x101ab31a  3e60        str      r6, [r7]
0x101ab31c  4046        mov      r0, r8
0x101ab31e  23f01bfb    bl       #0x101ce958
0x101ab322  35e7        b        #0x101ab190
0x101ab324  0522        movs     r2, #5
0x101ab326  cde900ab    strd     sl, fp, [sp]
0x101ab32a  4449        ldr      r1, [pc, #0x110]
0x101ab32c  4448        ldr      r0, [pc, #0x110]
0x101ab32e  0393        str      r3, [sp, #0xc]
0x101ab330  0293        str      r3, [sp, #8]
0x101ab332  2346        mov      r3, r4
0x101ab334  23f0a0f9    bl       #0x101ce678
0x101ab338  da44        add      sl, fp
0x101ab33a  0121        movs     r1, #1
0x101ab33c  0df11b00    add.w    r0, sp, #0x1b
0x101ab340  8df81b60    strb.w   r6, [sp, #0x1b]
0x101ab344  fff73efe    bl       #0x101aafc4
0x101ab348  a245        cmp      sl, r4
0x101ab34a  e7db        blt      #0x101ab31c
0x101ab34c  d9f80830    ldr.w    r3, [sb, #8]
0x101ab350  13b1        cbz      r3, #0x101ab358
0x101ab352  2146        mov      r1, r4
0x101ab354  3868        ldr      r0, [r7]
0x101ab356  9847        blx      r3
0x101ab358  3868        ldr      r0, [r7]
0x101ab35a  23f0fdfa    bl       #0x101ce958
0x101ab35e  0023        movs     r3, #0
0x101ab360  3b60        str      r3, [r7]
0x101ab362  dbe7        b        #0x101ab31c
0x101ab364  2046        mov      r0, r4
0x101ab366  23f09bf8    bl       #0x101ce4a0
0x101ab36a  0236        adds     r6, #2
0x101ab36c  0746        mov      r7, r0
0x101ab36e  0028        cmp      r0, #0
0x101ab370  a0d0        beq      #0x101ab2b4
0x101ab372  2346        mov      r3, r4
0x101ab374  3246        mov      r2, r6
0x101ab376  2146        mov      r1, r4
0x101ab378  23f096f9    bl       #0x101ce6a8
0x101ab37c  18b1        cbz      r0, #0x101ab386
0x101ab37e  3846        mov      r0, r7
0x101ab380  23f0eafa    bl       #0x101ce958
0x101ab384  cae7        b        #0x101ab31c
0x101ab386  2246        mov      r2, r4
0x101ab388  3946        mov      r1, r7
0x101ab38a  36f804a0    ldrh.w   sl, [r6, r4]
0x101ab38e  23f05bf8    bl       #0x101ce448
0x101ab392  0646        mov      r6, r0
0x101ab394  0390        str      r0, [sp, #0xc]
0x101ab396  cdf808a0    str.w    sl, [sp, #8]
0x101ab39a  7b68        ldr      r3, [r7, #4]
0x101ab39c  0522        movs     r2, #5
0x101ab39e  0193        str      r3, [sp, #4]
0x101ab3a0  3b68        ldr      r3, [r7]
0x101ab3a2  2649        ldr      r1, [pc, #0x98]
0x101ab3a4  0093        str      r3, [sp]
0x101ab3a6  2748        ldr      r0, [pc, #0x9c]
0x101ab3a8  2346        mov      r3, r4
0x101ab3aa  23f065f9    bl       #0x101ce678
0x101ab3ae  b245        cmp      sl, r6
0x101ab3b0  03d0        beq      #0x101ab3ba
0x101ab3b2  2548        ldr      r0, [pc, #0x94]
0x101ab3b4  00f0a8f8    bl       #0x101ab508
0x101ab3b8  e1e7        b        #0x101ab37e
0x101ab3ba  d9f80830    ldr.w    r3, [sb, #8]
0x101ab3be  002b        cmp      r3, #0
0x101ab3c0  ddd0        beq      #0x101ab37e
0x101ab3c2  2146        mov      r1, r4
0x101ab3c4  3846        mov      r0, r7
0x101ab3c6  9847        blx      r3
