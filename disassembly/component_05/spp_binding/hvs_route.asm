10163cc4 2de9f04f push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
10163cc8 01f10c06 add.w    r6, r1, #0xc
10163ccc 594b     ldr      r3, [pc, #0x164]
10163cce b6b2     uxth     r6, r6
10163cd0 87b0     sub      sp, #0x1c
10163cd2 8346     mov      fp, r0
10163cd4 3046     mov      r0, r6
10163cd6 1b68     ldr      r3, [r3]
10163cd8 0593     str      r3, [sp, #0x14]
10163cda 4ff00003 mov.w    r3, #0
10163cde 8846     mov      r8, r1
10163ce0 6af0defb bl       #0x101ce4a0
10163ce4 3346     mov      r3, r6
10163ce6 0446     mov      r4, r0
10163ce8 80b9     cbnz     r0, #0x10163d0c
10163cea 0122     movs     r2, #1
10163cec 5249     ldr      r1, [pc, #0x148]
10163cee 5348     ldr      r0, [pc, #0x14c]
10163cf0 6af0c2fc bl       #0x101ce678
10163cf4 4ff0ff35 mov.w    r5, #-1
10163cf8 4e4b     ldr      r3, [pc, #0x138]
10163cfa 1a68     ldr      r2, [r3]
10163cfc 059b     ldr      r3, [sp, #0x14]
10163cfe 5a40     eors     r2, r3
10163d00 4ff00003 mov.w    r3, #0
10163d04 00f09280 beq.w    #0x10163e2c
10163d08 6af08eff bl       #0x101cec28
10163d0c 0022     movs     r2, #0
10163d0e 3146     mov      r1, r6
10163d10 6af05afc bl       #0x101ce5c8
10163d14 0c23     movs     r3, #0xc
10163d16 3146     mov      r1, r6
10163d18 494a     ldr      r2, [pc, #0x124]
10163d1a 2046     mov      r0, r4
10163d1c 6af0c4fc bl       #0x101ce6a8
10163d20 0546     mov      r5, r0
10163d22 eaf773fa bl       #0x1014e20c
10163d26 0828     cmp      r0, #8
10163d28 4bd9     bls      #0x10163dc2
10163d2a e2f765fb bl       #0x101463f8
10163d2e 0128     cmp      r0, #1
10163d30 37d0     beq      #0x10163da2
10163d32 0023     movs     r3, #0
10163d34 03a8     add      r0, sp, #0xc
10163d36 0393     str      r3, [sp, #0xc]
10163d38 adf81030 strh.w   r3, [sp, #0x10]
10163d3c eaf7aefe bl       #0x1014ea9c
10163d40 03a8     add      r0, sp, #0xc
10163d42 ebf797f8 bl       #0x1014ee74
10163d46 8146     mov      sb, r0
10163d48 40b9     cbnz     r0, #0x10163d5c
10163d4a 0122     movs     r2, #1
10163d4c 3d49     ldr      r1, [pc, #0xf4]
10163d4e 3e48     ldr      r0, [pc, #0xf8]
10163d50 6af092fc bl       #0x101ce678
10163d54 2046     mov      r0, r4
10163d56 6af0fffd bl       #0x101ce958
10163d5a cbe7     b        #0x10163cf4
10163d5c 037a     ldrb     r3, [r0, #8]
10163d5e dff800a1 ldr.w    sl, [pc, #0x100]
10163d62 022b     cmp      r3, #2
10163d64 12d0     beq      #0x10163d8c
10163d66 1e21     movs     r1, #0x1e
10163d68 9af80070 ldrb.w   r7, [sl]
10163d6c 0137     adds     r7, #1
10163d6e ffb2     uxtb     r7, r7
10163d70 b7fbf1f2 udiv     r2, r7, r1
10163d74 01fb1272 mls      r2, r1, r2, r7
10163d78 d2b2     uxtb     r2, r2
10163d7a 012a     cmp      r2, #1
10163d7c 8af80070 strb.w   r7, [sl]
10163d80 04d1     bne      #0x10163d8c
10163d82 3249     ldr      r1, [pc, #0xc8]
10163d84 3248     ldr      r0, [pc, #0xc8]
10163d86 0097     str      r7, [sp]
10163d88 6af076fc bl       #0x101ce678
10163d8c 99f80830 ldrb.w   r3, [sb, #8]
10163d90 022b     cmp      r3, #2
10163d92 0cbf     ite      eq
10163d94 0022     moveq    r2, #0
10163d96 9af80020 ldrbne.w r2, [sl]
10163d9a 022b     cmp      r3, #2
10163d9c 8af80020 strb.w   r2, [sl]
10163da0 d8d1     bne      #0x10163d54
10163da2 0923     movs     r3, #9
10163da4 e371     strb     r3, [r4, #7]
10163da6 0023     movs     r3, #0
10163da8 03a8     add      r0, sp, #0xc
10163daa 0393     str      r3, [sp, #0xc]
10163dac adf81030 strh.w   r3, [sp, #0x10]
10163db0 eaf774fe bl       #0x1014ea9c
10163db4 0623     movs     r3, #6
10163db6 2046     mov      r0, r4
10163db8 1946     mov      r1, r3
10163dba 03aa     add      r2, sp, #0xc
10163dbc 6af074fc bl       #0x101ce6a8
10163dc0 0543     orrs     r5, r0
10163dc2 4fea1823 lsr.w    r3, r8, #8
10163dc6 e372     strb     r3, [r4, #0xb]
10163dc8 5a46     mov      r2, fp
10163dca 4346     mov      r3, r8
10163dcc 4146     mov      r1, r8
10163dce 84f80a80 strb.w   r8, [r4, #0xa]
10163dd2 04f10c00 add.w    r0, r4, #0xc
10163dd6 6af067fc bl       #0x101ce6a8
10163dda 0543     orrs     r5, r0
10163ddc 06d0     beq      #0x10163dec
10163dde 2b46     mov      r3, r5
10163de0 0122     movs     r2, #1
10163de2 1549     ldr      r1, [pc, #0x54]
10163de4 1b48     ldr      r0, [pc, #0x6c]
10163de6 6af047fc bl       #0x101ce678
10163dea b3e7     b        #0x10163d54
10163dec e9f758fd bl       #0x1014d8a0
10163df0 e379     ldrb     r3, [r4, #7]
10163df2 48f20732 movw     r2, #0x8307
10163df6 092b     cmp      r3, #9
10163df8 0096     str      r6, [sp]
10163dfa 2346     mov      r3, r4
10163dfc 18bf     it       ne
10163dfe 4ff40342 movne.w  r2, #0x8300
10163e02 0321     movs     r1, #3
10163e04 e9f792f9 bl       #0x1014d12c
10163e08 0646     mov      r6, r0
10163e0a 58b1     cbz      r0, #0x10163e24
10163e0c eaf7fef9 bl       #0x1014e20c
10163e10 0828     cmp      r0, #8
10163e12 94bf     ite      ls
10163e14 0023     movls    r3, #0
10163e16 0123     movhi    r3, #1
10163e18 0122     movs     r2, #1
10163e1a 0f49     ldr      r1, [pc, #0x3c]
10163e1c 0f48     ldr      r0, [pc, #0x3c]
10163e1e 0096     str      r6, [sp]
10163e20 6af02afc bl       #0x101ce678
10163e24 2046     mov      r0, r4
10163e26 6af097fd bl       #0x101ce958
10163e2a 65e7     b        #0x10163cf8
10163e2c 2846     mov      r0, r5
10163e2e 07b0     add      sp, #0x1c
