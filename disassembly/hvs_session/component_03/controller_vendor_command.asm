0007f128 13b5     push      {r0, r1, r4, lr}
0007f12a 1446     mov       r4, r2
0007f12c a2b1     cbz       r2, #0x7f158
0007f12e 02f10800 add.w     r0, r2, #8
0007f132 06f043f8 bl        #0x851bc
0007f136 0e23     movs      r3, #0xe
0007f138 a080     strh      r0, [r4, #4]
0007f13a 0020     movs      r0, #0
0007f13c 0093     str       r3, [sp]
0007f13e 0190     str       r0, [sp, #4]
0007f140 2346     mov       r3, r4
0007f142 4ff60b42 movw      r2, #0xfc0b
0007f146 0d21     movs      r1, #0xd
0007f148 d8f784fb bl        #0x57854
0007f14c 2046     mov       r0, r4
0007f14e 02b0     add       sp, #8
0007f150 bde81040 pop.w     {r4, lr}
0007f154 d2f76ebc b.w       #0x51a34
0007f158 02b0     add       sp, #8
0007f15a 10bd     pop       {r4, pc}
