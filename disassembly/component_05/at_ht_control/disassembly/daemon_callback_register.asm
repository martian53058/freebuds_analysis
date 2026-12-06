0x10095b48  10b5        push     {r4, lr}
0x10095b4a  0446        mov      r4, r0
0x10095b4c  03f0f7fb    bl       #0x1009933e
0x10095b50  0e4a        ldr      r2, [pc, #0x38]
0x10095b52  0023        movs     r3, #0
0x10095b54  1046        mov      r0, r2
0x10095b56  52f8041b    ldr      r1, [r2], #4
0x10095b5a  61b9        cbnz     r1, #0x10095b76
0x10095b5c  40f82340    str.w    r4, [r0, r3, lsl #2]
0x10095b60  0024        movs     r4, #0
0x10095b62  03f0eefb    bl       #0x10099342
0x10095b66  0a4b        ldr      r3, [pc, #0x28]
0x10095b68  0022        movs     r2, #0
0x10095b6a  0a49        ldr      r1, [pc, #0x28]
0x10095b6c  0a48        ldr      r0, [pc, #0x28]
0x10095b6e  03f0c1fc    bl       #0x100994f4
0x10095b72  2046        mov      r0, r4
0x10095b74  10bd        pop      {r4, pc}
0x10095b76  a142        cmp      r1, r4
0x10095b78  f0d0        beq      #0x10095b5c
0x10095b7a  0133        adds     r3, #1
0x10095b7c  032b        cmp      r3, #3
0x10095b7e  ead1        bne      #0x10095b56
0x10095b80  03f0dffb    bl       #0x10099342
0x10095b84  0f24        movs     r4, #0xf
0x10095b86  054b        ldr      r3, [pc, #0x14]
0x10095b88  eee7        b        #0x10095b68
0x10095b8a  00bf        nop      
0x10095b8c  6057        ldrsb    r0, [r4, r5]
0x10095b8e  0020        movs     r0, #0
0x10095b90  4f1f        subs     r7, r1, #5
0x10095b92  0020        movs     r0, #0
0x10095b94  11f40100    ands     r0, r1, #0x810000
0x10095b98  8642        cmp      r6, r0
