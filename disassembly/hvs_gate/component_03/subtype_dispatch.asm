000b19a8 2de9f041 push.w    {r4, r5, r6, r7, r8, lr}
000b19ac 0d46     mov       r5, r1
000b19ae 1646     mov       r6, r2
000b19b0 1f46     mov       r7, r3
000b19b2 98b1     cbz       r0, #0xb19dc
000b19b4 0f29     cmp       r1, #0xf
000b19b6 04d0     beq       #0xb19c2
000b19b8 0a46     mov       r2, r1
000b19ba 0948     ldr       r0, [pc, #0x24] ; [000b19e0]=ff03daa0
000b19bc 0949     ldr       r1, [pc, #0x24] ; [000b19e4]=53102131
000b19be 92f7f5fb bl        #0x441ac
000b19c2 094c     ldr       r4, [pc, #0x24] ; [000b19e8]=000b2ca0
000b19c4 04f17008 add.w     r8, r4, #0x70
000b19c8 2378     ldrb      r3, [r4]
000b19ca ab42     cmp       r3, r5
000b19cc 03d1     bne       #0xb19d6
000b19ce 3946     mov       r1, r7
000b19d0 3046     mov       r0, r6
000b19d2 6368     ldr       r3, [r4, #4]
000b19d4 9847     blx       r3
000b19d6 0834     adds      r4, #8
000b19d8 a045     cmp       r8, r4
000b19da f5d1     bne       #0xb19c8
000b19dc bde8f081 pop.w     {r4, r5, r6, r7, r8, pc}
