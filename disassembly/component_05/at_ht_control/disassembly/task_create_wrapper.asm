0x100a0248  70b5        push     {r4, r5, r6, lr}
0x100a024a  1e4b        ldr      r3, [pc, #0x78]
0x100a024c  8ab0        sub      sp, #0x28
0x100a024e  2f28        cmp      r0, #0x2f
0x100a0250  0446        mov      r4, r0
0x100a0252  0d46        mov      r5, r1
0x100a0254  1646        mov      r6, r2
0x100a0256  1b68        ldr      r3, [r3]
0x100a0258  0993        str      r3, [sp, #0x24]
0x100a025a  4ff00003    mov.w    r3, #0
0x100a025e  1ed8        bhi      #0x100a029e
0x100a0260  2422        movs     r2, #0x24
0x100a0262  0021        movs     r1, #0
0x100a0264  6846        mov      r0, sp
0x100a0266  1bf0b1fb    bl       #0x100bb9cc
0x100a026a  174b        ldr      r3, [pc, #0x5c]
0x100a026c  03ebc403    add.w    r3, r3, r4, lsl #3
0x100a0270  5868        ldr      r0, [r3, #4]
0x100a0272  d8b1        cbz      r0, #0x100a02ac
0x100a0274  0c22        movs     r2, #0xc
0x100a0276  6243        muls     r2, r4, r2
0x100a0278  144b        ldr      r3, [pc, #0x50]
0x100a027a  1549        ldr      r1, [pc, #0x54]
0x100a027c  03eb0414    add.w    r4, r3, r4, lsl #4
0x100a0280  8a58        ldr      r2, [r1, r2]
0x100a0282  6368        ldr      r3, [r4, #4]
0x100a0284  0092        str      r2, [sp]
0x100a0286  0590        str      r0, [sp, #0x14]
0x100a0288  0693        str      r3, [sp, #0x18]
0x100a028a  14f03fff    bl       #0x100b510c
0x100a028e  6a46        mov      r2, sp
0x100a0290  3146        mov      r1, r6
0x100a0292  2846        mov      r0, r5
0x100a0294  14f076ff    bl       #0x100b5184
0x100a0298  20b9        cbnz     r0, #0x100a02a4
0x100a029a  14f051ff    bl       #0x100b5140
0x100a029e  4ff0ff30    mov.w    r0, #-1
0x100a02a2  03e0        b        #0x100a02ac
0x100a02a4  a060        str      r0, [r4, #8]
0x100a02a6  14f04bff    bl       #0x100b5140
0x100a02aa  0020        movs     r0, #0
0x100a02ac  054b        ldr      r3, [pc, #0x14]
0x100a02ae  1a68        ldr      r2, [r3]
0x100a02b0  099b        ldr      r3, [sp, #0x24]
0x100a02b2  5a40        eors     r2, r3
0x100a02b4  4ff00003    mov.w    r3, #0
0x100a02b8  01d0        beq      #0x100a02be
0x100a02ba  1ff015fa    bl       #0x100bf6e8
0x100a02be  0ab0        add      sp, #0x28
0x100a02c0  70bd        pop      {r4, r5, r6, pc}
0x100a02c2  00bf        nop      
0x100a02c4  0c1f        subs     r4, r1, #4
0x100a02c6  0020        movs     r0, #0
0x100a02c8  5440        eors     r4, r2
0x100a02ca  0020        movs     r0, #0
0x100a02cc  3811        asrs     r0, r7, #4
0x100a02ce  0020        movs     r0, #0
0x100a02d0  143e        subs     r6, #0x14
0x100a02d2  0020        movs     r0, #0
0x100a02d4  2f28        cmp      r0, #0x2f
0x100a02d6  08b5        push     {r3, lr}
