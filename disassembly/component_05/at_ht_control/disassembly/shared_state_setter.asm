0x1019f764  37b5        push     {r0, r1, r2, r4, r5, lr}
0x1019f766  c4b2        uxtb     r4, r0
0x1019f768  0190        str      r0, [sp, #4]
0x1019f76a  20f0f9fe    bl       #0x101c0560
0x1019f76e  022c        cmp      r4, #2
0x1019f770  0e4d        ldr      r5, [pc, #0x38]
0x1019f772  01d0        beq      #0x1019f778
0x1019f774  052c        cmp      r4, #5
0x1019f776  0ed1        bne      #0x1019f796
0x1019f778  0a20        movs     r0, #0xa
0x1019f77a  fff709fe    bl       #0x1019f390
0x1019f77e  95f8c830    ldrb.w   r3, [r5, #0xc8]
0x1019f782  012b        cmp      r3, #1
0x1019f784  0fd1        bne      #0x1019f7a6
0x1019f786  8df80430    strb.w   r3, [sp, #4]
0x1019f78a  0198        ldr      r0, [sp, #4]
0x1019f78c  03b0        add      sp, #0xc
0x1019f78e  bde83040    pop.w    {r4, r5, lr}
0x1019f792  20f0f3be    b.w      #0x101c057c
0x1019f796  95f8c830    ldrb.w   r3, [r5, #0xc8]
0x1019f79a  002b        cmp      r3, #0
0x1019f79c  f5d0        beq      #0x1019f78a
0x1019f79e  0a20        movs     r0, #0xa
0x1019f7a0  fff784fe    bl       #0x1019f4ac
0x1019f7a4  f1e7        b        #0x1019f78a
0x1019f7a6  0020        movs     r0, #0
0x1019f7a8  03b0        add      sp, #0xc
0x1019f7aa  30bd        pop      {r4, r5, pc}
0x1019f7ac  d03e        subs     r6, #0xd0
0x1019f7ae  2a00        movs     r2, r5
0x1019f7b0  0520        movs     r0, #5
