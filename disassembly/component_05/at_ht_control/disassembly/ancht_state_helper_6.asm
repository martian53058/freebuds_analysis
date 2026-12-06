0x1019f7b6  0623        movs     r3, #6
0x1019f7b8  13b5        push     {r0, r1, r4, lr}
0x1019f7ba  8df80430    strb.w   r3, [sp, #4]
0x1019f7be  0023        movs     r3, #0
0x1019f7c0  8df80530    strb.w   r3, [sp, #5]
0x1019f7c4  8df80630    strb.w   r3, [sp, #6]
0x1019f7c8  0198        ldr      r0, [sp, #4]
0x1019f7ca  20f0c9fe    bl       #0x101c0560
0x1019f7ce  0a20        movs     r0, #0xa
0x1019f7d0  fff76cfe    bl       #0x1019f4ac
0x1019f7d4  0520        movs     r0, #5
0x1019f7d6  fff769fe    bl       #0x1019f4ac
0x1019f7da  0446        mov      r4, r0
0x1019f7dc  21f0a6fa    bl       #0x101c0d2c
0x1019f7e0  2046        mov      r0, r4
0x1019f7e2  02b0        add      sp, #8
0x1019f7e4  10bd        pop      {r4, pc}
