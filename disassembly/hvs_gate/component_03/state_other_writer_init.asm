00095f04 70b5     push      {r4, r5, r6, lr}
00095f06 86b0     sub       sp, #0x18
00095f08 0546     mov       r5, r0
00095f0a 08f013fe bl        #0x9eb34
00095f0e 10b9     cbnz      r0, #0x95f16
00095f10 0120     movs      r0, #1
00095f12 08f015fe bl        #0x9eb40
00095f16 8db1     cbz       r5, #0x95f3c
00095f18 09f0a0fb bl        #0x9f65c
00095f1c 50b1     cbz       r0, #0x95f34
00095f1e 2c78     ldrb      r4, [r5]
00095f20 012c     cmp       r4, #1
00095f22 07d1     bne       #0x95f34
00095f24 6b78     ldrb      r3, [r5, #1]
00095f26 2bb1     cbz       r3, #0x95f34
00095f28 2046     mov       r0, r4
00095f2a 08f019fe bl        #0x9eb60
00095f2e 2046     mov       r0, r4
00095f30 08f028fe bl        #0x9eb84
00095f34 95f82300 ldrb.w    r0, [r5, #0x23]
00095f38 0bf03afd bl        #0xa19b0
