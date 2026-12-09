000bd29c 2de9f843 push.w    {r3, r4, r5, r6, r7, r8, sb, lr}
000bd2a0 02f10a09 add.w     sb, r2, #0xa
000bd2a4 1ffa89f9 uxth.w    sb, sb
000bd2a8 8046     mov       r8, r0
000bd2aa 0f46     mov       r7, r1
000bd2ac 4846     mov       r0, sb
000bd2ae 1e49     ldr       r1, [pc, #0x78] ; [000bd328]=019801f8
000bd2b0 1446     mov       r4, r2
000bd2b2 1e46     mov       r6, r3
000bd2b4 94f77cfb bl        #0x519b0
000bd2b8 0546     mov       r5, r0
000bd2ba 98b3     cbz       r0, #0xbd324
000bd2bc 4b46     mov       r3, sb
000bd2be 0022     movs      r2, #0
000bd2c0 4946     mov       r1, sb
000bd2c2 63f00bff bl        #0x1210dc
000bd2c6 5a23     movs      r3, #0x5a
000bd2c8 2b70     strb      r3, [r5]
000bd2ca 0023     movs      r3, #0
000bd2cc eb70     strb      r3, [r5, #3]
000bd2ce 2b71     strb      r3, [r5, #4]
000bd2d0 4fea1823 lsr.w     r3, r8, #8
000bd2d4 6b71     strb      r3, [r5, #5]
000bd2d6 85f80680 strb.w    r8, [r5, #6]
000bd2da 0fb3     cbz       r7, #0xbd320
000bd2dc 2346     mov       r3, r4
000bd2de 3a46     mov       r2, r7
000bd2e0 2146     mov       r1, r4
000bd2e2 e81d     adds      r0, r5, #7
000bd2e4 64f0eff9 bl        #0x1216c6
000bd2e8 d0b9     cbnz      r0, #0xbd320
000bd2ea 0734     adds      r4, #7
000bd2ec a4b2     uxth      r4, r4
000bd2ee e31e     subs      r3, r4, #3
000bd2f0 c3f30722 ubfx      r2, r3, #8, #8
000bd2f4 2146     mov       r1, r4
000bd2f6 6a70     strb      r2, [r5, #1]
000bd2f8 ab70     strb      r3, [r5, #2]
000bd2fa 2846     mov       r0, r5
000bd2fc fff7b6ff bl        #0xbd26c
000bd300 030a     lsrs      r3, r0, #8
000bd302 2b55     strb      r3, [r5, r4]
000bd304 631c     adds      r3, r4, #1
000bd306 9bb2     uxth      r3, r3
000bd308 a11c     adds      r1, r4, #2
000bd30a e854     strb      r0, [r5, r3]
000bd30c 3246     mov       r2, r6
000bd30e 2846     mov       r0, r5
000bd310 89b2     uxth      r1, r1
000bd312 fff709ff bl        #0xbd128
000bd316 2846     mov       r0, r5
000bd318 bde8f843 pop.w     {r3, r4, r5, r6, r7, r8, sb, lr}
000bd31c 94f78abb b.w       #0x51a34
000bd320 0724     movs      r4, #7
000bd322 e4e7     b         #0xbd2ee
000bd324 bde8f883 pop.w     {r3, r4, r5, r6, r7, r8, sb, pc}
