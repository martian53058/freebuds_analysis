101502e0 1fb5     push     {r0, r1, r2, r3, r4, lr}
101502e2 154b     ldr      r3, [pc, #0x54]
101502e4 154c     ldr      r4, [pc, #0x54]
101502e6 1b68     ldr      r3, [r3]
101502e8 0393     str      r3, [sp, #0xc]
101502ea 4ff00003 mov.w    r3, #0
101502ee 7ef04bf9 bl       #0x101ce588
101502f2 134d     ldr      r5, [pc, #0x4c]
101502f4 4ff0ff32 mov.w    r2, #-1
101502f8 2920     movs     r0, #0x29
101502fa 01a9     add      r1, sp, #4
101502fc 7ef09cf9 bl       #0x101ce638
10150300 0028     cmp      r0, #0
10150302 f7d1     bne      #0x101502f4
10150304 0298     ldr      r0, [sp, #8]
10150306 28b9     cbnz     r0, #0x10150314
10150308 0122     movs     r2, #1
1015030a 2146     mov      r1, r4
1015030c 2846     mov      r0, r5
1015030e 7ef0b3f9 bl       #0x101ce678
10150312 efe7     b        #0x101502f4
10150314 9df80420 ldrb.w   r2, [sp, #4]
10150318 4ab9     cbnz     r2, #0x1015032e
1015031a bdf80610 ldrh.w   r1, [sp, #6]
1015031e fff7fffe bl       #0x10150120
10150322 0298     ldr      r0, [sp, #8]
10150324 7ef018fb bl       #0x101ce958
10150328 0023     movs     r3, #0
1015032a 0293     str      r3, [sp, #8]
1015032c e2e7     b        #0x101502f4
1015032e 012a     cmp      r2, #1
10150330 f7d1     bne      #0x10150322
10150332 9df80520 ldrb.w   r2, [sp, #5]
10150336 f0e7     b        #0x1015031a
