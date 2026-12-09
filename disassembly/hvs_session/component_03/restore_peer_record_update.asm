000a1b5c 2de9f041 push.w    {r4, r5, r6, r7, r8, lr}
000a1b60 0421     movs      r1, #4
000a1b62 0646     mov       r6, r0
000a1b64 1448     ldr       r0, [pc, #0x50] ; [000a1bb8]=0001e11c
000a1b66 fff7f5fd bl        #0xa1754
000a1b6a fdf7e1fe bl        #0x9f930
000a1b6e 0546     mov       r5, r0
000a1b70 30b1     cbz       r0, #0xa1b80
000a1b72 0027     movs      r7, #0
000a1b74 4ff09a08 mov.w     r8, #0x9a
000a1b78 eb7b     ldrb      r3, [r5, #0xf]
000a1b7a fcb2     uxtb      r4, r7
000a1b7c a342     cmp       r3, r4
000a1b7e 01d8     bhi       #0xa1b84
000a1b80 bde8f081 pop.w     {r4, r5, r6, r7, r8, pc}
000a1b84 08fb0454 mla       r4, r8, r4, r5
000a1b88 1234     adds      r4, #0x12
000a1b8a 0622     movs      r2, #6
000a1b8c 2146     mov       r1, r4
000a1b8e 3046     mov       r0, r6
000a1b90 81f07cfa bl        #0x12308c
000a1b94 0137     adds      r7, #1
000a1b96 0028     cmp       r0, #0
000a1b98 eed1     bne       #0xa1b78
000a1b9a 9a23     movs      r3, #0x9a
000a1b9c 3246     mov       r2, r6
000a1b9e 1946     mov       r1, r3
000a1ba0 2046     mov       r0, r4
000a1ba2 7ff090fd bl        #0x1216c6
000a1ba6 0028     cmp       r0, #0
000a1ba8 ead1     bne       #0xa1b80
000a1baa 2846     mov       r0, r5
000a1bac bde8f041 pop.w     {r4, r5, r6, r7, r8, lr}
000a1bb0 0421     movs      r1, #4
000a1bb2 fff7e8bd b.w       #0xa1786
000a1bb6 00bf     nop       
