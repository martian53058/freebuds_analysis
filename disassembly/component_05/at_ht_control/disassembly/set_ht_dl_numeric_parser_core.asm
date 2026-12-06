0x100bbfd8  2de9f043    push.w   {r4, r5, r6, r7, r8, sb, lr}
0x100bbfdc  8646        mov      lr, r0
0x100bbfde  0d46        mov      r5, r1
0x100bbfe0  354f        ldr      r7, [pc, #0xd4]
0x100bbfe2  2846        mov      r0, r5
0x100bbfe4  15f8014b    ldrb     r4, [r5], #1
0x100bbfe8  e65d        ldrb     r6, [r4, r7]
0x100bbfea  16f00806    ands     r6, r6, #8
0x100bbfee  f8d1        bne      #0x100bbfe2
0x100bbff0  2d2c        cmp      r4, #0x2d
0x100bbff2  2fd1        bne      #0x100bc054
0x100bbff4  0126        movs     r6, #1
0x100bbff6  2c78        ldrb     r4, [r5]
0x100bbff8  851c        adds     r5, r0, #2
0x100bbffa  002b        cmp      r3, #0
0x100bbffc  57d0        beq      #0x100bc0ae
0x100bbffe  102b        cmp      r3, #0x10
0x100bc000  09d1        bne      #0x100bc016
0x100bc002  302c        cmp      r4, #0x30
0x100bc004  07d1        bne      #0x100bc016
0x100bc006  2878        ldrb     r0, [r5]
0x100bc008  00f0df00    and      r0, r0, #0xdf
0x100bc00c  5828        cmp      r0, #0x58
0x100bc00e  49d1        bne      #0x100bc0a4
0x100bc010  1023        movs     r3, #0x10
0x100bc012  6c78        ldrb     r4, [r5, #1]
0x100bc014  0235        adds     r5, #2
0x100bc016  4ff0ff38    mov.w    r8, #-1
0x100bc01a  b8fbf3f8    udiv     r8, r8, r3
0x100bc01e  0027        movs     r7, #0
0x100bc020  03fb08f9    mul      sb, r3, r8
0x100bc024  3846        mov      r0, r7
0x100bc026  6fea0909    mvn.w    sb, sb
0x100bc02a  a4f1300c    sub.w    ip, r4, #0x30
0x100bc02e  bcf1090f    cmp.w    ip, #9
0x100bc032  14d8        bhi      #0x100bc05e
0x100bc034  6446        mov      r4, ip
0x100bc036  a342        cmp      r3, r4
0x100bc038  22dd        ble      #0x100bc080
0x100bc03a  002f        cmp      r7, #0
0x100bc03c  1ddb        blt      #0x100bc07a
0x100bc03e  8045        cmp      r8, r0
0x100bc040  1bd3        blo      #0x100bc07a
0x100bc042  01d1        bne      #0x100bc048
0x100bc044  a145        cmp      sb, r4
0x100bc046  18db        blt      #0x100bc07a
0x100bc048  0127        movs     r7, #1
0x100bc04a  00fb0340    mla      r0, r0, r3, r4
0x100bc04e  15f8014b    ldrb     r4, [r5], #1
0x100bc052  eae7        b        #0x100bc02a
0x100bc054  2b2c        cmp      r4, #0x2b
0x100bc056  04bf        itt      eq
0x100bc058  2c78        ldrbeq   r4, [r5]
0x100bc05a  851c        addeq    r5, r0, #2
0x100bc05c  cde7        b        #0x100bbffa
0x100bc05e  a4f1410c    sub.w    ip, r4, #0x41
0x100bc062  bcf1190f    cmp.w    ip, #0x19
0x100bc066  01d8        bhi      #0x100bc06c
0x100bc068  373c        subs     r4, #0x37
0x100bc06a  e4e7        b        #0x100bc036
0x100bc06c  a4f1610c    sub.w    ip, r4, #0x61
0x100bc070  bcf1190f    cmp.w    ip, #0x19
0x100bc074  04d8        bhi      #0x100bc080
0x100bc076  573c        subs     r4, #0x57
0x100bc078  dde7        b        #0x100bc036
0x100bc07a  4ff0ff37    mov.w    r7, #-1
0x100bc07e  e6e7        b        #0x100bc04e
0x100bc080  002f        cmp      r7, #0
0x100bc082  07da        bge      #0x100bc094
0x100bc084  2223        movs     r3, #0x22
0x100bc086  4ff0ff30    mov.w    r0, #-1
0x100bc08a  cef80030    str.w    r3, [lr]
0x100bc08e  32b9        cbnz     r2, #0x100bc09e
0x100bc090  bde8f083    pop.w    {r4, r5, r6, r7, r8, sb, pc}
0x100bc094  06b1        cbz      r6, #0x100bc098
0x100bc096  4042        rsbs     r0, r0, #0
0x100bc098  002a        cmp      r2, #0
0x100bc09a  f9d0        beq      #0x100bc090
0x100bc09c  07b1        cbz      r7, #0x100bc0a0
0x100bc09e  691e        subs     r1, r5, #1
0x100bc0a0  1160        str      r1, [r2]
0x100bc0a2  f5e7        b        #0x100bc090
0x100bc0a4  3024        movs     r4, #0x30
0x100bc0a6  002b        cmp      r3, #0
0x100bc0a8  b5d1        bne      #0x100bc016
0x100bc0aa  0823        movs     r3, #8
0x100bc0ac  b3e7        b        #0x100bc016
0x100bc0ae  302c        cmp      r4, #0x30
0x100bc0b0  a9d0        beq      #0x100bc006
0x100bc0b2  0a23        movs     r3, #0xa
0x100bc0b4  afe7        b        #0x100bc016
0x100bc0b6  00bf        nop      
0x100bc0b8  094b        ldr      r3, [pc, #0x24]
0x100bc0ba  0020        movs     r0, #0
0x100bc0bc  1346        mov      r3, r2
0x100bc0be  0a46        mov      r2, r1
