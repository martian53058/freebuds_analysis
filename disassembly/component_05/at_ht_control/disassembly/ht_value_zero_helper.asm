0x101c042c  10b5        push     {r4, lr}
0x101c042e  dff7c2f9    bl       #0x1019f7b6
0x101c0432  0446        mov      r4, r0
0x101c0434  40f20440    movw     r0, #0x404
0x101c0438  bff75efb    bl       #0x1017faf8
0x101c043c  0346        mov      r3, r0
0x101c043e  20b1        cbz      r0, #0x101c044a
0x101c0440  0522        movs     r2, #5
0x101c0442  0349        ldr      r1, [pc, #0xc]
0x101c0444  0348        ldr      r0, [pc, #0xc]
0x101c0446  0ef017f9    bl       #0x101ce678
0x101c044a  2046        mov      r0, r4
0x101c044c  10bd        pop      {r4, pc}
