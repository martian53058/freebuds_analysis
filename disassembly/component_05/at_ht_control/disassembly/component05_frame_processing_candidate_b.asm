0x100a5090  2de9f74f    push.w   {r0, r1, r2, r4, r5, r6, r7, r8, sb, sl, fp, lr}
0x100a5094  0628        cmp      r0, #6
0x100a5096  0446        mov      r4, r0
0x100a5098  8846        mov      r8, r1
0x100a509a  9146        mov      sb, r2
0x100a509c  1d46        mov      r5, r3
0x100a509e  0c9f        ldr      r7, [sp, #0x30]
0x100a50a0  00f2a580    bhi.w    #0x100a51ee
0x100a50a4  04f024f8    bl       #0x100a90f0
0x100a50a8  0028        cmp      r0, #0
0x100a50aa  00f0a280    beq.w    #0x100a51f2
0x100a50ae  2046        mov      r0, r4
0x100a50b0  03f0eeff    bl       #0x100a9090
0x100a50b4  0646        mov      r6, r0
0x100a50b6  b8f1000f    cmp.w    r8, #0
0x100a50ba  03d1        bne      #0x100a50c4
0x100a50bc  b9f1000f    cmp.w    sb, #0
0x100a50c0  40f09980    bne.w    #0x100a51f6
0x100a50c4  15b9        cbnz     r5, #0x100a50cc
0x100a50c6  002f        cmp      r7, #0
0x100a50c8  40f09580    bne.w    #0x100a51f6
0x100a50cc  b7fbf6fb    udiv     fp, r7, r6
0x100a50d0  06fb1b77    mls      r7, r6, fp, r7
0x100a50d4  002f        cmp      r7, #0
0x100a50d6  40f08e80    bne.w    #0x100a51f6
0x100a50da  2046        mov      r0, r4
0x100a50dc  04f094f8    bl       #0x100a9208
0x100a50e0  dff818a1    ldr.w    sl, [pc, #0x118]
0x100a50e4  0090        str      r0, [sp]
0x100a50e6  5af82410    ldr.w    r1, [sl, r4, lsl #2]
0x100a50ea  2046        mov      r0, r4
0x100a50ec  fff746fe    bl       #0x100a4d7c
0x100a50f0  009b        ldr      r3, [sp]
0x100a50f2  7bb9        cbnz     r3, #0x100a5114
0x100a50f4  2046        mov      r0, r4
0x100a50f6  fff721fd    bl       #0x100a4b3c
0x100a50fa  58b1        cbz      r0, #0x100a5114
0x100a50fc  2046        mov      r0, r4
0x100a50fe  5af82410    ldr.w    r1, [sl, r4, lsl #2]
0x100a5102  fff713fe    bl       #0x100a4d2c
0x100a5106  2046        mov      r0, r4
0x100a5108  04f098f8    bl       #0x100a923c
0x100a510c  0420        movs     r0, #4
0x100a510e  03b0        add      sp, #0xc
0x100a5110  bde8f08f    pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0x100a5114  0af0c4fa    bl       #0x100af6a0
0x100a5118  2046        mov      r0, r4
0x100a511a  03f089fe    bl       #0x100a8e30
0x100a511e  009b        ldr      r3, [sp]
0x100a5120  83b9        cbnz     r3, #0x100a5144
0x100a5122  0321        movs     r1, #3
0x100a5124  2046        mov      r0, r4
0x100a5126  03f02dff    bl       #0x100a8f84
0x100a512a  5946        mov      r1, fp
0x100a512c  2046        mov      r0, r4
0x100a512e  03f07bff    bl       #0x100a9028
0x100a5132  2046        mov      r0, r4
0x100a5134  03f068fe    bl       #0x100a8e08
0x100a5138  b8f1000f    cmp.w    r8, #0
0x100a513c  0bd1        bne      #0x100a5156
0x100a513e  0af0e5fa    bl       #0x100af70c
0x100a5142  dbe7        b        #0x100a50fc
0x100a5144  0221        movs     r1, #2
0x100a5146  2046        mov      r0, r4
0x100a5148  03f01cff    bl       #0x100a8f84
0x100a514c  0121        movs     r1, #1
0x100a514e  2046        mov      r0, r4
0x100a5150  03f02cff    bl       #0x100a8fac
0x100a5154  ede7        b        #0x100a5132
0x100a5156  002e        cmp      r6, #0
0x100a5158  f1d0        beq      #0x100a513e
0x100a515a  b9fbf6f3    udiv     r3, sb, r6
0x100a515e  4ff00009    mov.w    sb, #0
0x100a5162  0193        str      r3, [sp, #4]
0x100a5164  019b        ldr      r3, [sp, #4]
0x100a5166  4b45        cmp      r3, sb
0x100a5168  0bd8        bhi      #0x100a5182
0x100a516a  3dbb        cbnz     r5, #0x100a51bc
0x100a516c  009b        ldr      r3, [sp]
0x100a516e  c3b3        cbz      r3, #0x100a51e2
0x100a5170  0af0ccfa    bl       #0x100af70c
0x100a5174  2046        mov      r0, r4
0x100a5176  5af82410    ldr.w    r1, [sl, r4, lsl #2]
0x100a517a  fff7d7fd    bl       #0x100a4d2c
0x100a517e  0020        movs     r0, #0
0x100a5180  c5e7        b        #0x100a510e
0x100a5182  2046        mov      r0, r4
0x100a5184  03f08efe    bl       #0x100a8ea4
0x100a5188  0028        cmp      r0, #0
0x100a518a  ebd0        beq      #0x100a5164
0x100a518c  4146        mov      r1, r8
0x100a518e  3246        mov      r2, r6
