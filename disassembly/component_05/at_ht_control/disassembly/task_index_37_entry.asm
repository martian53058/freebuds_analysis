0x1018aba8  2de9f04f    push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0x1018abac  834b        ldr      r3, [pc, #0x20c]
0x1018abae  a9b0        sub      sp, #0xa4
0x1018abb0  1b68        ldr      r3, [r3]
0x1018abb2  2793        str      r3, [sp, #0x9c]
0x1018abb4  4ff00003    mov.w    r3, #0
0x1018abb8  43f0e6fc    bl       #0x101ce588
0x1018abbc  804d        ldr      r5, [pc, #0x200]
0x1018abbe  4ff0ff32    mov.w    r2, #-1
0x1018abc2  2520        movs     r0, #0x25
0x1018abc4  1aa9        add      r1, sp, #0x68
0x1018abc6  43f037fd    bl       #0x101ce638
0x1018abca  0646        mov      r6, r0
0x1018abcc  0028        cmp      r0, #0
0x1018abce  f6d1        bne      #0x1018abbe
0x1018abd0  1920        movs     r0, #0x19
0x1018abd2  43f0d1fe    bl       #0x101ce978
0x1018abd6  9df86840    ldrb.w   r4, [sp, #0x68]
0x1018abda  082c        cmp      r4, #8
0x1018abdc  00f0d181    beq.w    #0x1018af82
0x1018abe0  0b2c        cmp      r4, #0xb
0x1018abe2  00f03c82    beq.w    #0x1018b05e
0x1018abe6  002c        cmp      r4, #0
0x1018abe8  40f06382    bne.w    #0x1018b0b2
0x1018abec  1c22        movs     r2, #0x1c
0x1018abee  2146        mov      r1, r4
0x1018abf0  13a8        add      r0, sp, #0x4c
0x1018abf2  43f0f1fc    bl       #0x101ce5d8
0x1018abf6  229e        ldr      r6, [sp, #0x88]
0x1018abf8  0894        str      r4, [sp, #0x20]
0x1018abfa  96f85200    ldrb.w   r0, [r6, #0x52]
0x1018abfe  43f00ffe    bl       #0x101ce820
0x1018ac02  96f85230    ldrb.w   r3, [r6, #0x52]
0x1018ac06  0246        mov      r2, r0
0x1018ac08  38b9        cbnz     r0, #0x1018ac1a
0x1018ac0a  6e49        ldr      r1, [pc, #0x1b8]
0x1018ac0c  6e48        ldr      r0, [pc, #0x1b8]
0x1018ac0e  43f033fd    bl       #0x101ce678
0x1018ac12  1920        movs     r0, #0x19
0x1018ac14  43f068fc    bl       #0x101ce4e8
0x1018ac18  d1e7        b        #0x1018abbe
0x1018ac1a  022b        cmp      r3, #2
0x1018ac1c  07d0        beq      #0x1018ac2e
0x1018ac1e  042b        cmp      r3, #4
0x1018ac20  71d0        beq      #0x1018ad06
0x1018ac22  2246        mov      r2, r4
0x1018ac24  6949        ldr      r1, [pc, #0x1a4]
0x1018ac26  6a48        ldr      r0, [pc, #0x1a8]
0x1018ac28  43f026fd    bl       #0x101ce678
0x1018ac2c  f1e7        b        #0x1018ac12
0x1018ac2e  1c22        movs     r2, #0x1c
0x1018ac30  2146        mov      r1, r4
0x1018ac32  09a8        add      r0, sp, #0x24
0x1018ac34  cde91044    strd     r4, r4, [sp, #0x40]
0x1018ac38  1294        str      r4, [sp, #0x48]
0x1018ac3a  43f0cdfc    bl       #0x101ce5d8
0x1018ac3e  1c23        movs     r3, #0x1c
0x1018ac40  1caa        add      r2, sp, #0x70
0x1018ac42  1946        mov      r1, r3
0x1018ac44  09a8        add      r0, sp, #0x24
0x1018ac46  43f02ffd    bl       #0x101ce6a8
0x1018ac4a  58b1        cbz      r0, #0x1018ac64
0x1018ac4c  2246        mov      r2, r4
0x1018ac4e  0346        mov      r3, r0
0x1018ac50  5c49        ldr      r1, [pc, #0x170]
0x1018ac52  6048        ldr      r0, [pc, #0x180]
0x1018ac54  43f010fd    bl       #0x101ce678
0x1018ac58  0022        movs     r2, #0
0x1018ac5a  96f85230    ldrb.w   r3, [r6, #0x52]
0x1018ac5e  5949        ldr      r1, [pc, #0x164]
0x1018ac60  5d48        ldr      r0, [pc, #0x174]
0x1018ac62  d4e7        b        #0x1018ac0e
0x1018ac64  229b        ldr      r3, [sp, #0x88]
0x1018ac66  5d4a        ldr      r2, [pc, #0x174]
0x1018ac68  9b6c        ldr      r3, [r3, #0x48]
0x1018ac6a  1168        ldr      r1, [r2]
0x1018ac6c  1360        str      r3, [r2]
0x1018ac6e  099a        ldr      r2, [sp, #0x24]
0x1018ac70  1669        ldr      r6, [r2, #0x10]
0x1018ac72  5eb1        cbz      r6, #0x1018ac8c
0x1018ac74  0322        movs     r2, #3
0x1018ac76  96fbf2f6    sdiv     r6, r6, r2
0x1018ac7a  5b1a        subs     r3, r3, r1
0x1018ac7c  b3fbf6fa    udiv     sl, r3, r6
0x1018ac80  a046        mov      r8, r4
0x1018ac82  2746        mov      r7, r4
0x1018ac84  dff85891    ldr.w    sb, [pc, #0x158]
0x1018ac88  4645        cmp      r6, r8
0x1018ac8a  1fdc        bgt      #0x1018accc
0x1018ac8c  544e        ldr      r6, [pc, #0x150]
0x1018ac8e  2046        mov      r0, r4
0x1018ac90  3368        ldr      r3, [r6]
0x1018ac92  5b6a        ldr      r3, [r3, #0x24]
0x1018ac94  9847        blx      r3
0x1018ac96  0028        cmp      r0, #0
0x1018ac98  bbd0        beq      #0x1018ac12
0x1018ac9a  3368        ldr      r3, [r6]
0x1018ac9c  1c21        movs     r1, #0x1c
0x1018ac9e  9b6a        ldr      r3, [r3, #0x28]
0x1018aca0  08aa        add      r2, sp, #0x20
0x1018aca2  13a8        add      r0, sp, #0x4c
0x1018aca4  9847        blx      r3
0x1018aca6  2b68        ldr      r3, [r5]
0x1018aca8  4e48        ldr      r0, [pc, #0x138]
0x1018acaa  0133        adds     r3, #1
0x1018acac  2b60        str      r3, [r5]
0x1018acae  1023        movs     r3, #0x10
0x1018acb0  13aa        add      r2, sp, #0x4c
0x1018acb2  1946        mov      r1, r3
0x1018acb4  ddf82090    ldr.w    sb, [sp, #0x20]
0x1018acb8  43f0f6fc    bl       #0x101ce6a8
0x1018acbc  0446        mov      r4, r0
0x1018acbe  0028        cmp      r0, #0
0x1018acc0  6fd0        beq      #0x1018ada2
0x1018acc2  0346        mov      r3, r0
0x1018acc4  0022        movs     r2, #0
0x1018acc6  4849        ldr      r1, [pc, #0x120]
0x1018acc8  4848        ldr      r0, [pc, #0x120]
0x1018acca  a0e7        b        #0x1018ac0e
0x1018accc  099a        ldr      r2, [sp, #0x24]
0x1018acce  0020        movs     r0, #0
0x1018acd0  02eb4703    add.w    r3, r2, r7, lsl #1
0x1018acd4  b3f91430    ldrsh.w  r3, [r3, #0x14]
0x1018acd8  10a9        add      r1, sp, #0x40
0x1018acda  1093        str      r3, [sp, #0x40]
0x1018acdc  02eb4703    add.w    r3, r2, r7, lsl #1
0x1018ace0  b3f91630    ldrsh.w  r3, [r3, #0x16]
0x1018ace4  02eb4702    add.w    r2, r2, r7, lsl #1
0x1018ace8  1193        str      r3, [sp, #0x44]
0x1018acea  b2f91830    ldrsh.w  r3, [r2, #0x18]
0x1018acee  0c22        movs     r2, #0xc
0x1018acf0  1293        str      r3, [sp, #0x48]
0x1018acf2  d9f80030    ldr.w    r3, [sb]
0x1018acf6  08f10108    add.w    r8, r8, #1
0x1018acfa  d3f820b0    ldr.w    fp, [r3, #0x20]
0x1018acfe  5346        mov      r3, sl
0x1018ad00  d847        blx      fp
0x1018ad02  0337        adds     r7, #3
0x1018ad04  c0e7        b        #0x1018ac88
0x1018ad06  1822        movs     r2, #0x18
0x1018ad08  2146        mov      r1, r4
0x1018ad0a  09a8        add      r0, sp, #0x24
0x1018ad0c  cde91044    strd     r4, r4, [sp, #0x40]
0x1018ad10  1294        str      r4, [sp, #0x48]
0x1018ad12  43f061fc    bl       #0x101ce5d8
0x1018ad16  1823        movs     r3, #0x18
0x1018ad18  1caa        add      r2, sp, #0x70
0x1018ad1a  1946        mov      r1, r3
0x1018ad1c  09a8        add      r0, sp, #0x24
0x1018ad1e  43f0c3fc    bl       #0x101ce6a8
0x1018ad22  20b1        cbz      r0, #0x1018ad2e
0x1018ad24  0346        mov      r3, r0
0x1018ad26  2246        mov      r2, r4
