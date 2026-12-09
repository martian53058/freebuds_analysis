1015dbac 2de9f341 push.w   {r0, r1, r4, r5, r6, r7, r8, lr}
1015dbb0 01f10c05 add.w    r5, r1, #0xc
1015dbb4 adb2     uxth     r5, r5
1015dbb6 8046     mov      r8, r0
1015dbb8 2846     mov      r0, r5
1015dbba 0e46     mov      r6, r1
1015dbbc 70f070fc bl       #0x101ce4a0
1015dbc0 2b46     mov      r3, r5
1015dbc2 0446     mov      r4, r0
1015dbc4 38b9     cbnz     r0, #0x1015dbd6
1015dbc6 0122     movs     r2, #1
1015dbc8 2649     ldr      r1, [pc, #0x98]
1015dbca 2748     ldr      r0, [pc, #0x9c]
1015dbcc 02b0     add      sp, #8
1015dbce bde8f041 pop.w    {r4, r5, r6, r7, r8, lr}
1015dbd2 70f051bd b.w      #0x101ce678
1015dbd6 0022     movs     r2, #0
1015dbd8 2946     mov      r1, r5
1015dbda 70f0f5fc bl       #0x101ce5c8
1015dbde fef739fc bl       #0x1015c454
1015dbe2 0c23     movs     r3, #0xc
1015dbe4 0246     mov      r2, r0
1015dbe6 2946     mov      r1, r5
1015dbe8 2046     mov      r0, r4
1015dbea 70f05dfd bl       #0x101ce6a8
1015dbee a179     ldrb     r1, [r4, #6]
1015dbf0 627a     ldrb     r2, [r4, #9]
1015dbf2 237a     ldrb     r3, [r4, #8]
1015dbf4 0191     str      r1, [sp, #4]
1015dbf6 e179     ldrb     r1, [r4, #7]
1015dbf8 43ea0223 orr.w    r3, r3, r2, lsl #8
1015dbfc 0746     mov      r7, r0
1015dbfe 0122     movs     r2, #1
1015dc00 1a48     ldr      r0, [pc, #0x68]
1015dc02 0091     str      r1, [sp]
1015dc04 1a49     ldr      r1, [pc, #0x68]
1015dc06 70f037fd bl       #0x101ce678
1015dc0a 6379     ldrb     r3, [r4, #5]
1015dc0c 0022     movs     r2, #0
1015dc0e 0193     str      r3, [sp, #4]
1015dc10 6378     ldrb     r3, [r4, #1]
1015dc12 1849     ldr      r1, [pc, #0x60]
1015dc14 0093     str      r3, [sp]
1015dc16 2378     ldrb     r3, [r4]
1015dc18 1748     ldr      r0, [pc, #0x5c]
1015dc1a 70f02dfd bl       #0x101ce678
1015dc1e 330a     lsrs     r3, r6, #8
1015dc20 e372     strb     r3, [r4, #0xb]
1015dc22 4246     mov      r2, r8
1015dc24 3346     mov      r3, r6
1015dc26 3146     mov      r1, r6
1015dc28 a672     strb     r6, [r4, #0xa]
1015dc2a 04f10c00 add.w    r0, r4, #0xc
1015dc2e 70f03bfd bl       #0x101ce6a8
1015dc32 57ea0003 orrs.w   r3, r7, r0
1015dc36 0ad0     beq      #0x1015dc4e
1015dc38 0122     movs     r2, #1
1015dc3a 1049     ldr      r1, [pc, #0x40]
1015dc3c 1048     ldr      r0, [pc, #0x40]
1015dc3e 70f01bfd bl       #0x101ce678
1015dc42 2046     mov      r0, r4
1015dc44 02b0     add      sp, #8
1015dc46 bde8f041 pop.w    {r4, r5, r6, r7, r8, lr}
1015dc4a 70f085be b.w      #0x101ce958
1015dc4e 2946     mov      r1, r5
1015dc50 2046     mov      r0, r4
1015dc52 f2f777fb bl       #0x10150344
1015dc56 0028     cmp      r0, #0
1015dc58 f3d0     beq      #0x1015dc42
1015dc5a 0122     movs     r2, #1
1015dc5c 0749     ldr      r1, [pc, #0x1c]
1015dc5e 0948     ldr      r0, [pc, #0x24]
1015dc60 ede7     b        #0x1015dc3e
