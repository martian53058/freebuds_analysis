000bd334 2de9ff41 push.w    {r0, r1, r2, r3, r4, r5, r6, r7, r8, lr}
000bd338 0446     mov       r4, r0
000bd33a 0d46     mov       r5, r1
000bd33c 0022     movs      r2, #0
000bd33e 0620     movs      r0, #6
000bd340 274b     ldr       r3, [pc, #0x9c] ; [000bd3e0]=0000cda4
000bd342 00fb02f1 mul       r1, r0, r2
000bd346 ce5a     ldrh      r6, [r1, r3]
000bd348 a642     cmp       r6, r4
000bd34a 3ed1     bne       #0xbd3ca
000bd34c 0b44     add       r3, r1
000bd34e 93f80480 ldrb.w    r8, [r3, #4]
000bd352 5f88     ldrh      r7, [r3, #2]
000bd354 63f03df9 bl        #0x1205d2
000bd358 0023     movs      r3, #0
000bd35a 8df80d30 strb.w    r3, [sp, #0xd]
000bd35e 48f60913 movw      r3, #0x8909
000bd362 9c42     cmp       r4, r3
000bd364 0646     mov       r6, r0
000bd366 8df80c80 strb.w    r8, [sp, #0xc]
000bd36a 29d0     beq       #0xbd3c0
000bd36c 20d8     bhi       #0xbd3b0
000bd36e b4f5044f cmp.w     r4, #0x8400
000bd372 28d0     beq       #0xbd3c6
000bd374 04f5f743 add.w     r3, r4, #0x7b80
000bd378 7e33     adds      r3, #0x7e
000bd37a 9bb2     uxth      r3, r3
000bd37c 022b     cmp       r3, #2
000bd37e 34bf     ite       lo
000bd380 3223     movlo     r3, #0x32
000bd382 0f23     movhs     r3, #0xf
000bd384 3a46     mov       r2, r7
000bd386 2946     mov       r1, r5
000bd388 2046     mov       r0, r4
000bd38a adf80e30 strh.w    r3, [sp, #0xe]
000bd38e 03ab     add       r3, sp, #0xc
000bd390 fff784ff bl        #0xbd29c
000bd394 63f01df9 bl        #0x1205d2
000bd398 801b     subs      r0, r0, r6
000bd39a 0190     str       r0, [sp, #4]
000bd39c 3b46     mov       r3, r7
000bd39e 2246     mov       r2, r4
000bd3a0 1049     ldr       r1, [pc, #0x40] ; [000bd3e4]=53301834
000bd3a2 1148     ldr       r0, [pc, #0x44] ; [000bd3e8]=ff044773
000bd3a4 0096     str       r6, [sp]
000bd3a6 86f701ff bl        #0x441ac
000bd3aa 04b0     add       sp, #0x10
000bd3ac bde8f081 pop.w     {r4, r5, r6, r7, r8, pc}
000bd3b0 48f60d13 movw      r3, #0x890d
000bd3b4 9c42     cmp       r4, r3
000bd3b6 0cbf     ite       eq
000bd3b8 4ff4fa63 moveq.w   r3, #0x7d0
000bd3bc 0f23     movne     r3, #0xf
000bd3be e1e7     b         #0xbd384
000bd3c0 4ff4fa63 mov.w     r3, #0x7d0
000bd3c4 dee7     b         #0xbd384
000bd3c6 3223     movs      r3, #0x32
000bd3c8 dce7     b         #0xbd384
000bd3ca 0132     adds      r2, #1
000bd3cc 452a     cmp       r2, #0x45
000bd3ce b8d1     bne       #0xbd342
000bd3d0 2246     mov       r2, r4
000bd3d2 0649     ldr       r1, [pc, #0x18] ; [000bd3ec]=53301921
000bd3d4 0648     ldr       r0, [pc, #0x18] ; [000bd3f0]=ff0447be
000bd3d6 04b0     add       sp, #0x10
000bd3d8 bde8f041 pop.w     {r4, r5, r6, r7, r8, lr}
000bd3dc 86f7e6be b.w       #0x441ac
