1014f11c 374d     ldr       r5, [pc, #0xdc] ; [1014f1fc]=002abef4
1014f11e 0122     movs      r2, #1
1014f120 6b78     ldrb      r3, [r5, #1]
1014f122 3749     ldr       r1, [pc, #0xdc] ; [1014f200]=0001f534
1014f124 0293     str       r3, [sp, #8]
1014f126 0378     ldrb      r3, [r0]
1014f128 0193     str       r3, [sp, #4]
1014f12a 0379     ldrb      r3, [r0, #4]
1014f12c 0093     str       r3, [sp]
1014f12e 4379     ldrb      r3, [r0, #5]
1014f130 3448     ldr       r0, [pc, #0xd0] ; [1014f204]=ff016172
1014f132 7ff0a1fa bl        #0x101ce678
1014f136 0623     movs      r3, #6
1014f138 ea1c     adds      r2, r5, #3
1014f13a 1946     mov       r1, r3
1014f13c 05a8     add       r0, sp, #0x14
1014f13e 7ff0b3fa bl        #0x101ce6a8
1014f142 20b1     cbz       r0, #0x1014f14e
1014f144 0122     movs      r2, #1
1014f146 3049     ldr       r1, [pc, #0xc0] ; [1014f208]=0001f510
1014f148 3048     ldr       r0, [pc, #0xc0] ; [1014f20c]=ff0161c8
1014f14a 7ff095fa bl        #0x101ce678
1014f14e 0623     movs      r3, #6
1014f150 2246     mov       r2, r4
1014f152 1946     mov       r1, r3
1014f154 2e48     ldr       r0, [pc, #0xb8] ; [1014f210]=002abefd
1014f156 7ff0a7fa bl        #0x101ce6a8
1014f15a 20b1     cbz       r0, #0x1014f166
1014f15c 0122     movs      r2, #1
1014f15e 2a49     ldr       r1, [pc, #0xa8] ; [1014f208]=0001f510
1014f160 2c48     ldr       r0, [pc, #0xb0] ; [1014f214]=ff0161f0
1014f162 7ff089fa bl        #0x101ce678
1014f166 2b78     ldrb      r3, [r5]
1014f168 022b     cmp       r3, #2
1014f16a 3dd0     beq       #0x1014f1e8
1014f16c 0622     movs      r2, #6
1014f16e 2146     mov       r1, r4
1014f170 2948     ldr       r0, [pc, #0xa4] ; [1014f218]=002abef7
1014f172 7ff09dfa bl        #0x101ce6b0
1014f176 38b3     cbz       r0, #0x1014f1c8
1014f178 2046     mov       r0, r4
1014f17a fef7dffc bl        #0x1014db3c
1014f17e 0623     movs      r3, #6
1014f180 0646     mov       r6, r0
1014f182 2246     mov       r2, r4
1014f184 1946     mov       r1, r3
1014f186 2448     ldr       r0, [pc, #0x90] ; [1014f218]=002abef7
1014f188 7ff08efa bl        #0x101ce6a8
1014f18c 20b1     cbz       r0, #0x1014f198
1014f18e 0122     movs      r2, #1
1014f190 1d49     ldr       r1, [pc, #0x74] ; [1014f208]=0001f510
1014f192 2248     ldr       r0, [pc, #0x88] ; [1014f21c]=ff016218
1014f194 7ff070fa bl        #0x101ce678
1014f198 6eb9     cbnz      r6, #0x1014f1b6
1014f19a 0122     movs      r2, #1
1014f19c 2049     ldr       r1, [pc, #0x80] ; [1014f220]=0001f520
1014f19e 2148     ldr       r0, [pc, #0x84] ; [1014f224]=ff016240
1014f1a0 7ff06afa bl        #0x101ce678
1014f1a4 144b     ldr       r3, [pc, #0x50] ; [1014f1f8]=20001f0c
1014f1a6 1a68     ldr       r2, [r3]
1014f1a8 079b     ldr       r3, [sp, #0x1c]
1014f1aa 5a40     eors      r2, r3
1014f1ac 4ff00003 mov.w     r3, #0
1014f1b0 20d0     beq       #0x1014f1f4
1014f1b2 7ff039fd bl        #0x101cec28
1014f1b6 707d     ldrb      r0, [r6, #0x15]
1014f1b8 fff7a0fa bl        #0x1014e6fc
1014f1bc 0122     movs      r2, #1
1014f1be 2b78     ldrb      r3, [r5]
1014f1c0 1949     ldr       r1, [pc, #0x64] ; [1014f228]=0001f541
1014f1c2 1a48     ldr       r0, [pc, #0x68] ; [1014f22c]=ff01626b
1014f1c4 7ff058fa bl        #0x101ce678
1014f1c8 1348     ldr       r0, [pc, #0x4c] ; [1014f218]=002abef7
1014f1ca fff773fe bl        #0x1014eeb4
1014f1ce 0622     movs      r2, #6
1014f1d0 1149     ldr       r1, [pc, #0x44] ; [1014f218]=002abef7
1014f1d2 05a8     add       r0, sp, #0x14
1014f1d4 7ff06cfa bl        #0x101ce6b0
1014f1d8 18b1     cbz       r0, #0x1014f1e2
1014f1da 0021     movs      r1, #0
1014f1dc 05a8     add       r0, sp, #0x14
1014f1de fff7ddfb bl        #0x1014e99c
1014f1e2 fff797fc bl        #0x1014eb14
1014f1e6 dde7     b         #0x1014f1a4
1014f1e8 0122     movs      r2, #1
1014f1ea 1149     ldr       r1, [pc, #0x44] ; [1014f230]=0001f530
1014f1ec 1148     ldr       r0, [pc, #0x44] ; [1014f234]=ff016288
1014f1ee 7ff043fa bl        #0x101ce678
1014f1f2 e9e7     b         #0x1014f1c8
1014f1f4 08b0     add       sp, #0x20
1014f1f6 70bd     pop       {r4, r5, r6, pc}
