0x101884da  2e4f        ldr      r7, [pc, #0xb8]
0x101884dc  9a42        cmp      r2, r3
0x101884de  05d0        beq      #0x101884ec
0x101884e0  0a23        movs     r3, #0xa
0x101884e2  3b80        strh     r3, [r7]
0x101884e4  cef788f9    bl       #0x101567f8
0x101884e8  4378        ldrb     r3, [r0, #1]
0x101884ea  3370        strb     r3, [r6]
0x101884ec  3e88        ldrh     r6, [r7]
0x101884ee  002e        cmp      r6, #0
0x101884f0  46d1        bne      #0x10188580
0x101884f2  cef781f9    bl       #0x101567f8
0x101884f6  284b        ldr      r3, [pc, #0xa0]
0x101884f8  4278        ldrb     r2, [r0, #1]
0x101884fa  1b88        ldrh     r3, [r3]
0x101884fc  2373        strb     r3, [r4, #0xc]
0x101884fe  4abb        cbnz     r2, #0x10188554
0x10188500  0120        movs     r0, #1
0x10188502  264b        ldr      r3, [pc, #0x98]
0x10188504  6073        strb     r0, [r4, #0xd]
0x10188506  1b88        ldrh     r3, [r3]
0x10188508  f3b9        cbnz     r3, #0x10188548
0x1018850a  fff7bdfe    bl       #0x10188288
0x1018850e  6423        movs     r3, #0x64
0x10188510  2a68        ldr      r2, [r5]
0x10188512  b2fbf3f1    udiv     r1, r2, r3
0x10188516  03fb1122    mls      r2, r3, r1, r2
0x1018851a  9ab9        cbnz     r2, #0x10188544
0x1018851c  2049        ldr      r1, [pc, #0x80]
0x1018851e  2148        ldr      r0, [pc, #0x84]
0x10188520  46f0aaf8    bl       #0x101ce678
0x10188524  6423        movs     r3, #0x64
0x10188526  2a68        ldr      r2, [r5]
0x10188528  b2fbf3f1    udiv     r1, r2, r3
0x1018852c  03fb1122    mls      r2, r3, r1, r2
0x10188530  42b9        cbnz     r2, #0x10188544
0x10188532  1d4b        ldr      r3, [pc, #0x74]
0x10188534  1d49        ldr      r1, [pc, #0x74]
0x10188536  1b68        ldr      r3, [r3]
0x10188538  1d48        ldr      r0, [pc, #0x74]
0x1018853a  0093        str      r3, [sp]
0x1018853c  1d4b        ldr      r3, [pc, #0x74]
0x1018853e  1b68        ldr      r3, [r3]
0x10188540  46f09af8    bl       #0x101ce678
0x10188544  03b0        add      sp, #0xc
0x10188546  f0bd        pop      {r4, r5, r6, r7, pc}
0x10188548  40f24121    movw     r1, #0x241
0x1018854c  0e48        ldr      r0, [pc, #0x38]
0x1018854e  fff701fa    bl       #0x10187954
0x10188552  dce7        b        #0x1018850e
0x10188554  0227        movs     r7, #2
0x10188556  3246        mov      r2, r6
0x10188558  2b68        ldr      r3, [r5]
0x1018855a  1749        ldr      r1, [pc, #0x5c]
0x1018855c  1748        ldr      r0, [pc, #0x5c]
0x1018855e  6773        strb     r7, [r4, #0xd]
0x10188560  46f08af8    bl       #0x101ce678
0x10188564  3846        mov      r0, r7
0x10188566  fff78ffe    bl       #0x10188288
