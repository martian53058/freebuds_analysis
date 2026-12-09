101646a4 73b5     push      {r0, r1, r4, r5, r6, lr}
101646a6 0446     mov       r4, r0
101646a8 38b9     cbnz      r0, #0x101646ba
101646aa 0122     movs      r2, #1
101646ac 1249     ldr       r1, [pc, #0x48] ; [101646f8]=0001f510
101646ae 1348     ldr       r0, [pc, #0x4c] ; [101646fc]=ff02c0be
101646b0 02b0     add       sp, #8
101646b2 bde87040 pop.w     {r4, r5, r6, lr}
101646b6 69f0dfbf b.w       #0x101ce678
101646ba 0378     ldrb      r3, [r0]
101646bc 104d     ldr       r5, [pc, #0x40] ; [10164700]=002ac708
101646be 2b70     strb      r3, [r5]
101646c0 0bb9     cbnz      r3, #0x101646c6
101646c2 fff749fa bl        #0x10163b58
101646c6 0c23     movs      r3, #0xc
101646c8 0e4e     ldr       r6, [pc, #0x38] ; [10164704]=002ac709
101646ca 1946     mov       r1, r3
101646cc 3046     mov       r0, r6
101646ce 621c     adds      r2, r4, #1
101646d0 69f0eaff bl        #0x101ce6a8
101646d4 18b1     cbz       r0, #0x101646de
101646d6 0122     movs      r2, #1
101646d8 0749     ldr       r1, [pc, #0x1c] ; [101646f8]=0001f510
101646da 0b48     ldr       r0, [pc, #0x2c] ; [10164708]=ff02c0ef
101646dc e8e7     b         #0x101646b0
101646de f379     ldrb      r3, [r6, #7]
101646e0 0122     movs      r2, #1
101646e2 0093     str       r3, [sp]
101646e4 0949     ldr       r1, [pc, #0x24] ; [1016470c]=0001f532
101646e6 2b78     ldrb      r3, [r5]
101646e8 0948     ldr       r0, [pc, #0x24] ; [10164710]=ff02c11a
101646ea 69f0c5ff bl        #0x101ce678
101646ee 02b0     add       sp, #8
101646f0 bde87040 pop.w     {r4, r5, r6, lr}
101646f4 fff7f8b9 b.w       #0x10163ae8
