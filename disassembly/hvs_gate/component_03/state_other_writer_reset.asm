00095304 08b5     push      {r3, lr}
00095306 09f08ffb bl        #0x9ea28
0009530a 0328     cmp       r0, #3
0009530c 09d0     beq       #0x95322
0009530e 0428     cmp       r0, #4
00095310 14d0     beq       #0x9533c
00095312 0128     cmp       r0, #1
00095314 15d1     bne       #0x95342
00095316 4ff4ca60 mov.w     r0, #0x650
0009531a bde80840 pop.w     {r3, lr}
0009531e 32f07bba b.w       #0xc7818
00095322 0020     movs      r0, #0
00095324 09f01cfc bl        #0x9eb60
00095328 0af048fe bl        #0x9ffbc
0009532c 0af067f9 bl        #0x9f5fe
00095330 38b1     cbz       r0, #0x95342
00095332 bde80840 pop.w     {r3, lr}
00095336 0420     movs      r0, #4
00095338 1bf012be b.w       #0xb0f60
0009533c 40f25160 movw      r0, #0x651
00095340 ebe7     b         #0x9531a
00095342 08bd     pop       {r3, pc}
