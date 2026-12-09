0009833c 70b5     push      {r4, r5, r6, lr}
0009833e aa28     cmp       r0, #0xaa
00098340 0c46     mov       r4, r1
00098342 86b0     sub       sp, #0x18
00098344 3fd1     bne       #0x983c6
00098346 0029     cmp       r1, #0
00098348 3dd0     beq       #0x983c6
0009834a 07f0a3f8 bl        #0x9f494
0009834e 0028     cmp       r0, #0
00098350 39d0     beq       #0x983c6
00098352 2546     mov       r5, r4
00098354 15f8016b ldrb      r6, [r5], #1
00098358 2846     mov       r0, r5
0009835a 0cf0dff8 bl        #0xa451c
0009835e 8642     cmp       r6, r0
00098360 31d0     beq       #0x983c6
00098362 6378     ldrb      r3, [r4, #1]
00098364 2278     ldrb      r2, [r4]
00098366 0193     str       r3, [sp, #4]
00098368 6379     ldrb      r3, [r4, #5]
0009836a 1849     ldr       r1, [pc, #0x60] ; [000983cc]=53092024
0009836c 1848     ldr       r0, [pc, #0x60] ; [000983d0]=ff031b70
0009836e 0093     str       r3, [sp]
00098370 a379     ldrb      r3, [r4, #6]
00098372 abf71bff bl        #0x441ac
00098376 0722     movs      r2, #7
00098378 2378     ldrb      r3, [r4]
0009837a 2521     movs      r1, #0x25
0009837c 0120     movs      r0, #1
0009837e a9f7b7ff bl        #0x422f0
00098382 2846     mov       r0, r5
00098384 2178     ldrb      r1, [r4]
00098386 0cf093f8 bl        #0xa44b0
0009838a 2946     mov       r1, r5
0009838c 02a8     add       r0, sp, #8
0009838e 08f01dfc bl        #0xa0bcc
00098392 02a8     add       r0, sp, #8
00098394 0023     movs      r3, #0
00098396 2a46     mov       r2, r5
00098398 0d21     movs      r1, #0xd
0009839a 28f005fb bl        #0xc09a8
0009839e 2846     mov       r0, r5
000983a0 08f016f9 bl        #0xa05d0
000983a4 10b1     cbz       r0, #0x983ac
000983a6 0320     movs      r0, #3
000983a8 0ef080ff bl        #0xa72ac
000983ac 2378     ldrb      r3, [r4]
000983ae 012b     cmp       r3, #1
000983b0 09d0     beq       #0x983c6
000983b2 18f09bfb bl        #0xb0aec
000983b6 30b1     cbz       r0, #0x983c6
000983b8 40f2f230 movw      r0, #0x3f2
000983bc 06b0     add       sp, #0x18
000983be bde87040 pop.w     {r4, r5, r6, lr}
000983c2 2af040bc b.w       #0xc2c46
000983c6 06b0     add       sp, #0x18
000983c8 70bd     pop       {r4, r5, r6, pc}
000983ca 00bf     nop       
