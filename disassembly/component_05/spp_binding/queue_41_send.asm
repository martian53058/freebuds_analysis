10150344 70b5     push     {r4, r5, r6, lr}
10150346 274b     ldr      r3, [pc, #0x9c]
10150348 86b0     sub      sp, #0x18
1015034a 0b29     cmp      r1, #0xb
1015034c 0c46     mov      r4, r1
1015034e 1b68     ldr      r3, [r3]
10150350 0593     str      r3, [sp, #0x14]
10150352 4ff00003 mov.w    r3, #0
10150356 10d8     bhi      #0x1015037a
10150358 0122     movs     r2, #1
1015035a 0b46     mov      r3, r1
1015035c 2248     ldr      r0, [pc, #0x88]
1015035e 2349     ldr      r1, [pc, #0x8c]
10150360 7ef08af9 bl       #0x101ce678
10150364 4ff0ff30 mov.w    r0, #-1
10150368 1e4b     ldr      r3, [pc, #0x78]
1015036a 1a68     ldr      r2, [r3]
1015036c 059b     ldr      r3, [sp, #0x14]
1015036e 5a40     eors     r2, r3
10150370 4ff00003 mov.w    r3, #0
10150374 33d0     beq      #0x101503de
10150376 7ef057fc bl       #0x101cec28
1015037a 01f10d06 add.w    r6, r1, #0xd
1015037e b6b2     uxth     r6, r6
10150380 0190     str      r0, [sp, #4]
10150382 0121     movs     r1, #1
10150384 3046     mov      r0, r6
10150386 7ef09bf9 bl       #0x101ce6c0
1015038a 019a     ldr      r2, [sp, #4]
1015038c 0546     mov      r5, r0
1015038e 20b9     cbnz     r0, #0x1015039a
10150390 3346     mov      r3, r6
10150392 0122     movs     r2, #1
10150394 1549     ldr      r1, [pc, #0x54]
10150396 1648     ldr      r0, [pc, #0x58]
10150398 e2e7     b        #0x10150360
1015039a 2346     mov      r3, r4
1015039c 3146     mov      r1, r6
1015039e 7ef083f9 bl       #0x101ce6a8
101503a2 40b1     cbz      r0, #0x101503b6
101503a4 0122     movs     r2, #1
101503a6 1349     ldr      r1, [pc, #0x4c]
101503a8 1348     ldr      r0, [pc, #0x4c]
101503aa 7ef065f9 bl       #0x101ce678
101503ae 2846     mov      r0, r5
101503b0 7ef0d2fa bl       #0x101ce958
101503b4 d6e7     b        #0x10150364
101503b6 8df80c00 strb.w   r0, [sp, #0xc]
101503ba 03a9     add      r1, sp, #0xc
101503bc 2920     movs     r0, #0x29
101503be 0495     str      r5, [sp, #0x10]
101503c0 adf80e40 strh.w   r4, [sp, #0xe]
101503c4 7ef0d0f9 bl       #0x101ce768
101503c8 0028     cmp      r0, #0
101503ca cdd0     beq      #0x10150368
101503cc 2846     mov      r0, r5
101503ce 7ef0c3fa bl       #0x101ce958
101503d2 0122     movs     r2, #1
101503d4 0749     ldr      r1, [pc, #0x1c]
101503d6 0948     ldr      r0, [pc, #0x24]
101503d8 7ef04ef9 bl       #0x101ce678
101503dc c2e7     b        #0x10150364
101503de 06b0     add      sp, #0x18
101503e0 70bd     pop      {r4, r5, r6, pc}
