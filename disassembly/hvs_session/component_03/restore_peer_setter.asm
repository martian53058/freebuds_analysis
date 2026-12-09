000a44b0 73b5     push      {r0, r1, r4, r5, r6, lr}
000a44b2 0d46     mov       r5, r1
000a44b4 0646     mov       r6, r0
000a44b6 fbf7e5fe bl        #0xa0284
000a44ba fdf7a1fc bl        #0xa1e00
000a44be 0446     mov       r4, r0
000a44c0 10b3     cbz       r0, #0xa4508
000a44c2 072d     cmp       r5, #7
000a44c4 07d9     bls       #0xa44d6
000a44c6 2a46     mov       r2, r5
000a44c8 1049     ldr       r1, [pc, #0x40] ; [000a450c]=531c5021
000a44ca 1148     ldr       r0, [pc, #0x44] ; [000a4510]=ff037310
000a44cc 02b0     add       sp, #8
000a44ce bde87040 pop.w     {r4, r5, r6, lr}
000a44d2 9ff76bbe b.w       #0x441ac
000a44d6 3378     ldrb      r3, [r6]
000a44d8 2a46     mov       r2, r5
000a44da 0193     str       r3, [sp, #4]
000a44dc 3379     ldrb      r3, [r6, #4]
000a44de 0d49     ldr       r1, [pc, #0x34] ; [000a4514]=531c5024
000a44e0 0093     str       r3, [sp]
000a44e2 0d48     ldr       r0, [pc, #0x34] ; [000a4518]=ff03735e
000a44e4 7379     ldrb      r3, [r6, #5]
000a44e6 9ff761fe bl        #0x441ac
000a44ea 94f83e30 ldrb.w    r3, [r4, #0x3e]
000a44ee 2046     mov       r0, r4
000a44f0 65f30613 bfi       r3, r5, #4, #3
000a44f4 84f83e30 strb.w    r3, [r4, #0x3e]
000a44f8 fdf730fb bl        #0xa1b5c
000a44fc 2046     mov       r0, r4
000a44fe 02b0     add       sp, #8
000a4500 bde87040 pop.w     {r4, r5, r6, lr}
000a4504 fef78db9 b.w       #0xa2822
000a4508 02b0     add       sp, #8
000a450a 70bd     pop       {r4, r5, r6, pc}
