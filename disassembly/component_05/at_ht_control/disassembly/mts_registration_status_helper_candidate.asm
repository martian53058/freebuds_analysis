0x100bf6b2  10b5        push     {r4, lr}
0x100bf6b4  0446        mov      r4, r0
0x100bf6b6  78b1        cbz      r0, #0x100bf6d8
0x100bf6b8  7046        mov      r0, lr
0x100bf6ba  fff7cdff    bl       #0x100bf658
0x100bf6be  f3f743fc    bl       #0x100b2f48
0x100bf6c2  2146        mov      r1, r4
0x100bf6c4  f3f746fc    bl       #0x100b2f54
0x100bf6c8  0446        mov      r4, r0
0x100bf6ca  28b9        cbnz     r0, #0x100bf6d8
0x100bf6cc  0346        mov      r3, r0
0x100bf6ce  0522        movs     r2, #5
0x100bf6d0  0321        movs     r1, #3
0x100bf6d2  8120        movs     r0, #0x81
0x100bf6d4  27f034fc    bl       #0x100e6f40
0x100bf6d8  2046        mov      r0, r4
0x100bf6da  10bd        pop      {r4, pc}
0x100bf6dc  7146        mov      r1, lr
0x100bf6de  0b20        movs     r0, #0xb
0x100bf6e0  08b5        push     {r3, lr}
0x100bf6e2  dcf765fd    bl       #0x1009c1b0
0x100bf6e6  fee7        b        #0x100bf6e6
0x100bf6e8  7146        mov      r1, lr
0x100bf6ea  0b20        movs     r0, #0xb
0x100bf6ec  08b5        push     {r3, lr}
0x100bf6ee  dcf75ffd    bl       #0x1009c1b0
0x100bf6f2  fee7        b        #0x100bf6f2
0x100bf6f4  0428        cmp      r0, #4
0x100bf6f6  04d9        bls      #0x100bf702
0x100bf6f8  0022        movs     r2, #0
0x100bf6fa  0349        ldr      r1, [pc, #0xc]
0x100bf6fc  0348        ldr      r0, [pc, #0xc]
0x100bf6fe  d9f7f9be    b.w      #0x100994f4
0x100bf702  034b        ldr      r3, [pc, #0xc]
0x100bf704  1870        strb     r0, [r3]
0x100bf706  7047        bx       lr
0x100bf708  40f40100    orr      r0, r0, #0x810000
0x100bf70c  7539        subs     r1, #0x75
