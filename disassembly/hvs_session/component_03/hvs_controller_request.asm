000a8370 2de9f043 push.w    {r4, r5, r6, r7, r8, sb, lr}
000a8374 0446     mov       r4, r0
000a8376 89b0     sub       sp, #0x24
000a8378 30b9     cbnz      r0, #0xa8388
000a837a 4d49     ldr       r1, [pc, #0x134] ; [000a84b0]=53188e30
000a837c 4d48     ldr       r0, [pc, #0x134] ; [000a84b4]=ff03950e
000a837e 09b0     add       sp, #0x24
000a8380 bde8f043 pop.w     {r4, r5, r6, r7, r8, sb, lr}
000a8384 9bf712bf b.w       #0x441ac
000a8388 871c     adds      r7, r0, #2
000a838a 3846     mov       r0, r7
000a838c f7f7ddf8 bl        #0x9f54a
000a8390 50b9     cbnz      r0, #0xa83a8
000a8392 a378     ldrb      r3, [r4, #2]
000a8394 4849     ldr       r1, [pc, #0x120] ; [000a84b8]=53188e33
000a8396 0093     str       r3, [sp]
000a8398 a379     ldrb      r3, [r4, #6]
000a839a e279     ldrb      r2, [r4, #7]
000a839c 4748     ldr       r0, [pc, #0x11c] ; [000a84bc]=ff039547
000a839e 9bf705ff bl        #0x441ac
000a83a2 09b0     add       sp, #0x24
000a83a4 bde8f083 pop.w     {r4, r5, r6, r7, r8, sb, pc}
000a83a8 3846     mov       r0, r7
000a83aa fff719fc bl        #0xa7be0
000a83ae 0646     mov       r6, r0
000a83b0 30b9     cbnz      r0, #0xa83c0
000a83b2 a378     ldrb      r3, [r4, #2]
000a83b4 4049     ldr       r1, [pc, #0x100] ; [000a84b8]=53188e33
000a83b6 0093     str       r3, [sp]
000a83b8 a379     ldrb      r3, [r4, #6]
000a83ba e279     ldrb      r2, [r4, #7]
000a83bc 4048     ldr       r0, [pc, #0x100] ; [000a84c0]=ff03958b
000a83be eee7     b         #0xa839e
000a83c0 90f84c30 ldrb.w    r3, [r0, #0x4c]
000a83c4 2578     ldrb      r5, [r4]
000a83c6 94f80180 ldrb.w    r8, [r4, #1]
000a83ca 0193     str       r3, [sp, #4]
000a83cc 90f84d30 ldrb.w    r3, [r0, #0x4d]
000a83d0 2a46     mov       r2, r5
000a83d2 3c48     ldr       r0, [pc, #0xf0] ; [000a84c4]=ff0395d0
000a83d4 0093     str       r3, [sp]
000a83d6 3c49     ldr       r1, [pc, #0xf0] ; [000a84c8]=53188e34
000a83d8 4346     mov       r3, r8
000a83da 9bf7e7fe bl        #0x441ac
000a83de 3846     mov       r0, r7
000a83e0 f7f70df9 bl        #0x9f5fe
000a83e4 30b9     cbnz      r0, #0xa83f4
000a83e6 a378     ldrb      r3, [r4, #2]
000a83e8 3349     ldr       r1, [pc, #0xcc] ; [000a84b8]=53188e33
000a83ea 0093     str       r3, [sp]
000a83ec a379     ldrb      r3, [r4, #6]
000a83ee e279     ldrb      r2, [r4, #7]
000a83f0 3648     ldr       r0, [pc, #0xd8] ; [000a84cc]=ff039623
000a83f2 d4e7     b         #0xa839e
000a83f4 b8f1030f cmp.w     r8, #3
000a83f8 51d1     bne       #0xa849e
000a83fa 012d     cmp       r5, #1
000a83fc 86f84c50 strb.w    r5, [r6, #0x4c]
000a8400 0dd1     bne       #0xa841e
000a8402 96f84d30 ldrb.w    r3, [r6, #0x4d]
000a8406 012b     cmp       r3, #1
000a8408 09d1     bne       #0xa841e
000a840a 3a46     mov       r2, r7
000a840c 2221     movs      r1, #0x22
000a840e 0020     movs      r0, #0
000a8410 00f062f8 bl        #0xa84d8
000a8414 3a46     mov       r2, r7
000a8416 2221     movs      r1, #0x22
000a8418 2846     mov       r0, r5
000a841a 00f05df8 bl        #0xa84d8
000a841e 0e23     movs      r3, #0xe
000a8420 b8f1030f cmp.w     r8, #3
000a8424 1946     mov       r1, r3
000a8426 4ff00002 mov.w     r2, #0
000a842a 04a8     add       r0, sp, #0x10
000a842c 0cbf     ite       eq
000a842e 4ff07009 moveq.w   sb, #0x70
000a8432 4ff07109 movne.w   sb, #0x71
000a8436 96f84d60 ldrb.w    r6, [r6, #0x4d]
000a843a 78f04ffe bl        #0x1210dc
000a843e 0d23     movs      r3, #0xd
000a8440 8df81030 strb.w    r3, [sp, #0x10]
000a8444 a378     ldrb      r3, [r4, #2]
000a8446 2a46     mov       r2, r5
000a8448 0293     str       r3, [sp, #8]
000a844a a379     ldrb      r3, [r4, #6]
000a844c 2049     ldr       r1, [pc, #0x80] ; [000a84d0]=53188e35
000a844e 0193     str       r3, [sp, #4]
000a8450 e379     ldrb      r3, [r4, #7]
000a8452 2048     ldr       r0, [pc, #0x80] ; [000a84d4]=ff039668
000a8454 0093     str       r3, [sp]
000a8456 4346     mov       r3, r8
000a8458 8df81190 strb.w    sb, [sp, #0x11]
000a845c 9bf7a6fe bl        #0x441ac
000a8460 012d     cmp       r5, #1
000a8462 04bf     itt       eq
000a8464 0823     moveq     r3, #8
000a8466 adf81630 strheq.w  r3, [sp, #0x16]
000a846a 0623     movs      r3, #6
000a846c 3a46     mov       r2, r7
000a846e 1946     mov       r1, r3
000a8470 06a8     add       r0, sp, #0x18
000a8472 8df81250 strb.w    r5, [sp, #0x12]
000a8476 79f026f9 bl        #0x1216c6
000a847a 0028     cmp       r0, #0
000a847c 91d1     bne       #0xa83a2
000a847e 04a8     add       r0, sp, #0x10
000a8480 e7f706ff bl        #0x90290
000a8484 b8f1030f cmp.w     r8, #3
000a8488 8bd1     bne       #0xa83a2
000a848a 002d     cmp       r5, #0
000a848c 89d1     bne       #0xa83a2
000a848e 012e     cmp       r6, #1
000a8490 87d1     bne       #0xa83a2
000a8492 3a46     mov       r2, r7
000a8494 2221     movs      r1, #0x22
000a8496 3046     mov       r0, r6
000a8498 00f01ef8 bl        #0xa84d8
000a849c 81e7     b         #0xa83a2
000a849e 012d     cmp       r5, #1
000a84a0 86f84d50 strb.w    r5, [r6, #0x4d]
000a84a4 bbd1     bne       #0xa841e
000a84a6 96f84c30 ldrb.w    r3, [r6, #0x4c]
000a84aa 012b     cmp       r3, #1
000a84ac b7d1     bne       #0xa841e
000a84ae 78e7     b         #0xa83a2
