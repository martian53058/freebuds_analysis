10150120 2de9f04f push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
10150124 634b     ldr      r3, [pc, #0x18c]
10150126 8bb0     sub      sp, #0x2c
10150128 0c46     mov      r4, r1
1015012a 0546     mov      r5, r0
1015012c 9246     mov      sl, r2
1015012e 1b68     ldr      r3, [r3]
10150130 0993     str      r3, [sp, #0x24]
10150132 4ff00003 mov.w    r3, #0
10150136 7ef077fc bl       #0x101cea28
1015013a 0d2c     cmp      r4, #0xd
1015013c 0746     mov      r7, r0
1015013e 0591     str      r1, [sp, #0x14]
10150140 31d9     bls      #0x101501a6
10150142 95f80c80 ldrb.w   r8, [r5, #0xc]
10150146 6e7b     ldrb     r6, [r5, #0xd]
10150148 04f10d0b add.w    fp, r4, #0xd
1015014c 1ffa8bfb uxth.w   fp, fp
10150150 02e0     b        #0x10150158
10150152 0120     movs     r0, #1
10150154 7ef038fd bl       #0x101cebc8
10150158 02f036f8 bl       #0x101521c8
1015015c 8378     ldrb     r3, [r0, #2]
1015015e 002b     cmp      r3, #0
10150160 f7d1     bne      #0x10150152
10150162 06f049fb bl       #0x101567f8
10150166 90f80190 ldrb.w   sb, [r0, #1]
1015016a b9f1010f cmp.w    sb, #1
1015016e 40f09280 bne.w    #0x10150296
10150172 ab79     ldrb     r3, [r5, #6]
10150174 002b     cmp      r3, #0
10150176 40f08e80 bne.w    #0x10150296
1015017a baf10a0f cmp.w    sl, #0xa
1015017e 15d9     bls      #0x101501ac
10150180 2346     mov      r3, r4
10150182 4a46     mov      r2, sb
10150184 4c49     ldr      r1, [pc, #0x130]
10150186 4d48     ldr      r0, [pc, #0x134]
10150188 0196     str      r6, [sp, #4]
1015018a cdf80080 str.w    r8, [sp]
1015018e 7ef073fa bl       #0x101ce678
10150192 484b     ldr      r3, [pc, #0x120]
10150194 1a68     ldr      r2, [r3]
10150196 099b     ldr      r3, [sp, #0x24]
10150198 5a40     eors     r2, r3
1015019a 4ff00003 mov.w    r3, #0
1015019e 00f08580 beq.w    #0x101502ac
101501a2 7ef041fd bl       #0x101cec28
101501a6 0026     movs     r6, #0
101501a8 b046     mov      r8, r6
101501aa cde7     b        #0x10150148
101501ac 0af0b2fd bl       #0x1015ad14
101501b0 38b9     cbnz     r0, #0x101501c2
101501b2 2346     mov      r3, r4
101501b4 4a46     mov      r2, sb
101501b6 4049     ldr      r1, [pc, #0x100]
101501b8 4148     ldr      r0, [pc, #0x104]
101501ba 0196     str      r6, [sp, #4]
101501bc cdf80080 str.w    r8, [sp]
101501c0 e5e7     b        #0x1015018e
101501c2 2346     mov      r3, r4
101501c4 2a46     mov      r2, r5
101501c6 2146     mov      r1, r4
101501c8 05f10c00 add.w    r0, r5, #0xc
101501cc 7ef034fc bl       #0x101cea38
101501d0 0028     cmp      r0, #0
101501d2 38d0     beq      #0x10150246
101501d4 4a46     mov      r2, sb
101501d6 3b49     ldr      r1, [pc, #0xec]
101501d8 3b48     ldr      r0, [pc, #0xec]
101501da 7ef04dfa bl       #0x101ce678
101501de 4ff00909 mov.w    sb, #9
101501e2 4b46     mov      r3, sb
101501e4 0122     movs     r2, #1
101501e6 cde90048 strd     r4, r8, [sp]
101501ea 3849     ldr      r1, [pc, #0xe0]
101501ec 3848     ldr      r0, [pc, #0xe0]
101501ee 0296     str      r6, [sp, #8]
101501f0 7ef042fa bl       #0x101ce678
101501f4 7ef018fc bl       #0x101cea28
101501f8 059b     ldr      r3, [sp, #0x14]
101501fa c01b     subs     r0, r0, r7
101501fc 61eb0301 sbc.w    r1, r1, r3
10150200 b9f1040f cmp.w    sb, #4
10150204 05d1     bne      #0x10150212
10150206 41f28833 movw     r3, #0x1388
1015020a 9842     cmp      r0, r3
1015020c 71f10003 sbcs     r3, r1, #0
10150210 a2d3     blo      #0x10150158
10150212 7ef009fc bl       #0x101cea28
10150216 059b     ldr      r3, [sp, #0x14]
10150218 c01b     subs     r0, r0, r7
1015021a 61eb0301 sbc.w    r1, r1, r3
1015021e b9f1000f cmp.w    sb, #0
10150222 05d1     bne      #0x10150230
10150224 40f2e933 movw     r3, #0x3e9
10150228 9842     cmp      r0, r3
1015022a 71f10003 sbcs     r3, r1, #0
1015022e b0d3     blo      #0x10150192
10150230 0290     str      r0, [sp, #8]
10150232 4b46     mov      r3, sb
10150234 0122     movs     r2, #1
10150236 2749     ldr      r1, [pc, #0x9c]
10150238 2748     ldr      r0, [pc, #0x9c]
1015023a 0196     str      r6, [sp, #4]
1015023c cdf80080 str.w    r8, [sp]
10150240 7ef01afa bl       #0x101ce678
10150244 a5e7     b        #0x10150192
10150246 2b19     adds     r3, r5, r4
10150248 0af10102 add.w    r2, sl, #1
1015024c 1a73     strb     r2, [r3, #0xc]
1015024e 0af05dfd bl       #0x1015ad0c
10150252 0c22     movs     r2, #0xc
10150254 0146     mov      r1, r0
10150256 06a8     add      r0, sp, #0x18
10150258 7ef022f8 bl       #0x101ce2a0
1015025c 2a23     movs     r3, #0x2a
1015025e 8df81f30 strb.w   r3, [sp, #0x1f]
10150262 631c     adds     r3, r4, #1
10150264 adf82230 strh.w   r3, [sp, #0x22]
10150268 5946     mov      r1, fp
1015026a 0c23     movs     r3, #0xc
1015026c 2846     mov      r0, r5
1015026e 06aa     add      r2, sp, #0x18
10150270 7ef01afa bl       #0x101ce6a8
10150274 18b1     cbz      r0, #0x1015027e
10150276 4a46     mov      r2, sb
10150278 1249     ldr      r1, [pc, #0x48]
1015027a 1848     ldr      r0, [pc, #0x60]
1015027c ade7     b        #0x101501da
1015027e fdf70ffb bl       #0x1014d8a0
10150282 2b46     mov      r3, r5
10150284 4ff40342 mov.w    r2, #0x8300
10150288 0321     movs     r1, #3
1015028a cdf800b0 str.w    fp, [sp]
1015028e fcf74dff bl       #0x1014d12c
10150292 8146     mov      sb, r0
10150294 a5e7     b        #0x101501e2
10150296 fdf703fb bl       #0x1014d8a0
1015029a 2b46     mov      r3, r5
1015029c 4ff40342 mov.w    r2, #0x8300
101502a0 0321     movs     r1, #3
101502a2 0094     str      r4, [sp]
101502a4 fcf742ff bl       #0x1014d12c
101502a8 8146     mov      sb, r0
101502aa a3e7     b        #0x101501f4
101502ac 0bb0     add      sp, #0x2c
