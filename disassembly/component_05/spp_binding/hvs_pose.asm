10163e64 70b5     push     {r4, r5, r6, lr}
10163e66 224b     ldr      r3, [pc, #0x88]
10163e68 88b0     sub      sp, #0x20
10163e6a 1b68     ldr      r3, [r3]
10163e6c 0793     str      r3, [sp, #0x1c]
10163e6e 4ff00003 mov.w    r3, #0
10163e72 78b9     cbnz     r0, #0x10163e94
10163e74 0122     movs     r2, #1
10163e76 1f49     ldr      r1, [pc, #0x7c]
10163e78 1f48     ldr      r0, [pc, #0x7c]
10163e7a 6af0fdfb bl       #0x101ce678
10163e7e 4ff0ff30 mov.w    r0, #-1
10163e82 1b4b     ldr      r3, [pc, #0x6c]
10163e84 1a68     ldr      r2, [r3]
10163e86 079b     ldr      r3, [sp, #0x1c]
10163e88 5a40     eors     r2, r3
10163e8a 4ff00003 mov.w    r3, #0
10163e8e 2cd0     beq      #0x10163eea
10163e90 6af0cafe bl       #0x101cec28
10163e94 0423     movs     r3, #4
10163e96 1022     movs     r2, #0x10
10163e98 adf80e30 strh.w   r3, [sp, #0xe]
10163e9c 0024     movs     r4, #0
10163e9e 0223     movs     r3, #2
10163ea0 0126     movs     r6, #1
10163ea2 0490     str      r0, [sp, #0x10]
10163ea4 adf81620 strh.w   r2, [sp, #0x16]
10163ea8 0430     adds     r0, #4
10163eaa 0df10a02 add.w    r2, sp, #0xa
10163eae 0690     str      r0, [sp, #0x18]
10163eb0 0092     str      r2, [sp]
10163eb2 5921     movs     r1, #0x59
10163eb4 2b20     movs     r0, #0x2b
10163eb6 03aa     add      r2, sp, #0xc
10163eb8 adf80a40 strh.w   r4, [sp, #0xa]
10163ebc 8df80c60 strb.w   r6, [sp, #0xc]
10163ec0 8df81430 strb.w   r3, [sp, #0x14]
10163ec4 fdf76ef8 bl       #0x10160fa4
10163ec8 0546     mov      r5, r0
10163eca 28b9     cbnz     r0, #0x10163ed8
10163ecc 6af044fd bl       #0x101ce958
10163ed0 3246     mov      r2, r6
10163ed2 0849     ldr      r1, [pc, #0x20]
10163ed4 0948     ldr      r0, [pc, #0x24]
10163ed6 d0e7     b        #0x10163e7a
10163ed8 bdf80a10 ldrh.w   r1, [sp, #0xa]
10163edc fff7f2fe bl       #0x10163cc4
10163ee0 2846     mov      r0, r5
10163ee2 6af039fd bl       #0x101ce958
10163ee6 2046     mov      r0, r4
10163ee8 cbe7     b        #0x10163e82
10163eea 08b0     add      sp, #0x20
10163eec 70bd     pop      {r4, r5, r6, pc}
