0x100bbecc  012b        cmp      r3, #1
0x100bbece  2de9f047    push.w   {r4, r5, r6, r7, r8, sb, sl, lr}
0x100bbed2  8046        mov      r8, r0
0x100bbed4  01d0        beq      #0x100bbeda
0x100bbed6  242b        cmp      r3, #0x24
0x100bbed8  06d9        bls      #0x100bbee8
0x100bbeda  fff739fd    bl       #0x100bb950
0x100bbede  1623        movs     r3, #0x16
0x100bbee0  0360        str      r3, [r0]
0x100bbee2  0020        movs     r0, #0
0x100bbee4  bde8f087    pop.w    {r4, r5, r6, r7, r8, sb, sl, pc}
0x100bbee8  0d46        mov      r5, r1
0x100bbeea  354f        ldr      r7, [pc, #0xd4]
0x100bbeec  2846        mov      r0, r5
0x100bbeee  15f8014b    ldrb     r4, [r5], #1
0x100bbef2  e65d        ldrb     r6, [r4, r7]
0x100bbef4  16f00806    ands     r6, r6, #8
0x100bbef8  f8d1        bne      #0x100bbeec
0x100bbefa  2d2c        cmp      r4, #0x2d
0x100bbefc  2fd1        bne      #0x100bbf5e
0x100bbefe  0126        movs     r6, #1
0x100bbf00  2c78        ldrb     r4, [r5]
0x100bbf02  851c        adds     r5, r0, #2
0x100bbf04  002b        cmp      r3, #0
0x100bbf06  57d0        beq      #0x100bbfb8
0x100bbf08  102b        cmp      r3, #0x10
0x100bbf0a  09d1        bne      #0x100bbf20
0x100bbf0c  302c        cmp      r4, #0x30
0x100bbf0e  07d1        bne      #0x100bbf20
0x100bbf10  2878        ldrb     r0, [r5]
0x100bbf12  00f0df00    and      r0, r0, #0xdf
0x100bbf16  5828        cmp      r0, #0x58
0x100bbf18  49d1        bne      #0x100bbfae
0x100bbf1a  1023        movs     r3, #0x10
0x100bbf1c  6c78        ldrb     r4, [r5, #1]
0x100bbf1e  0235        adds     r5, #2
0x100bbf20  0027        movs     r7, #0
0x100bbf22  06f1004e    add.w    lr, r6, #-0x80000000
0x100bbf26  0ef1ff3e    add.w    lr, lr, #-1
0x100bbf2a  befbf3f9    udiv     sb, lr, r3
0x100bbf2e  3846        mov      r0, r7
0x100bbf30  03fb19ea    mls      sl, r3, sb, lr
0x100bbf34  a4f1300c    sub.w    ip, r4, #0x30
0x100bbf38  bcf1090f    cmp.w    ip, #9
0x100bbf3c  14d8        bhi      #0x100bbf68
0x100bbf3e  6446        mov      r4, ip
0x100bbf40  a342        cmp      r3, r4
0x100bbf42  22dd        ble      #0x100bbf8a
0x100bbf44  002f        cmp      r7, #0
0x100bbf46  1ddb        blt      #0x100bbf84
0x100bbf48  8145        cmp      sb, r0
0x100bbf4a  1bd3        blo      #0x100bbf84
0x100bbf4c  01d1        bne      #0x100bbf52
0x100bbf4e  a245        cmp      sl, r4
0x100bbf50  18db        blt      #0x100bbf84
0x100bbf52  0127        movs     r7, #1
0x100bbf54  00fb0340    mla      r0, r0, r3, r4
0x100bbf58  15f8014b    ldrb     r4, [r5], #1
0x100bbf5c  eae7        b        #0x100bbf34
0x100bbf5e  2b2c        cmp      r4, #0x2b
0x100bbf60  04bf        itt      eq
0x100bbf62  2c78        ldrbeq   r4, [r5]
0x100bbf64  851c        addeq    r5, r0, #2
0x100bbf66  cde7        b        #0x100bbf04
0x100bbf68  a4f1410c    sub.w    ip, r4, #0x41
0x100bbf6c  bcf1190f    cmp.w    ip, #0x19
0x100bbf70  01d8        bhi      #0x100bbf76
0x100bbf72  373c        subs     r4, #0x37
0x100bbf74  e4e7        b        #0x100bbf40
0x100bbf76  a4f1610c    sub.w    ip, r4, #0x61
0x100bbf7a  bcf1190f    cmp.w    ip, #0x19
0x100bbf7e  04d8        bhi      #0x100bbf8a
0x100bbf80  573c        subs     r4, #0x57
0x100bbf82  dde7        b        #0x100bbf40
0x100bbf84  4ff0ff37    mov.w    r7, #-1
0x100bbf88  e6e7        b        #0x100bbf58
0x100bbf8a  002f        cmp      r7, #0
0x100bbf8c  07da        bge      #0x100bbf9e
0x100bbf8e  2223        movs     r3, #0x22
0x100bbf90  7046        mov      r0, lr
0x100bbf92  c8f80030    str.w    r3, [r8]
0x100bbf96  002a        cmp      r2, #0
0x100bbf98  a4d0        beq      #0x100bbee4
0x100bbf9a  691e        subs     r1, r5, #1
0x100bbf9c  05e0        b        #0x100bbfaa
0x100bbf9e  06b1        cbz      r6, #0x100bbfa2
0x100bbfa0  4042        rsbs     r0, r0, #0
0x100bbfa2  002a        cmp      r2, #0
0x100bbfa4  9ed0        beq      #0x100bbee4
0x100bbfa6  002f        cmp      r7, #0
0x100bbfa8  f7d1        bne      #0x100bbf9a
0x100bbfaa  1160        str      r1, [r2]
0x100bbfac  9ae7        b        #0x100bbee4
0x100bbfae  3024        movs     r4, #0x30
0x100bbfb0  002b        cmp      r3, #0
0x100bbfb2  b5d1        bne      #0x100bbf20
0x100bbfb4  0823        movs     r3, #8
0x100bbfb6  b3e7        b        #0x100bbf20
0x100bbfb8  302c        cmp      r4, #0x30
0x100bbfba  a9d0        beq      #0x100bbf10
0x100bbfbc  0a23        movs     r3, #0xa
0x100bbfbe  afe7        b        #0x100bbf20
