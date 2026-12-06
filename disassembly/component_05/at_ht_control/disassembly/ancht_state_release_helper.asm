0x101c0d2c  08b5        push     {r3, lr}
0x101c0d2e  f4f7afff    bl       #0x101b5c90
0x101c0d32  0328        cmp      r0, #3
0x101c0d34  0ad1        bne      #0x101c0d4c
0x101c0d36  0648        ldr      r0, [pc, #0x18]
0x101c0d38  0522        movs     r2, #5
0x101c0d3a  0649        ldr      r1, [pc, #0x18]
0x101c0d3c  0df09cfc    bl       #0x101ce678
0x101c0d40  bde80840    pop.w    {r3, lr}
0x101c0d44  4ff4fa60    mov.w    r0, #0x7d0
0x101c0d48  fff79ebf    b.w      #0x101c0c88
0x101c0d4c  0020        movs     r0, #0
0x101c0d4e  08bd        pop      {r3, pc}
0x101c0d50  acfb06ff    umull    pc, pc, ip, r6
0x101c0d54  30f90100    ldrsh.w  r0, [r0, r1]
0x101c0d58  10b5        push     {r4, lr}
0x101c0d5a  0522        movs     r2, #5
0x101c0d5c  1649        ldr      r1, [pc, #0x58]
0x101c0d5e  1748        ldr      r0, [pc, #0x5c]
0x101c0d60  0df08afc    bl       #0x101ce678
0x101c0d64  1648        ldr      r0, [pc, #0x58]
0x101c0d66  f3f795fb    bl       #0x101b4494
0x101c0d6a  1648        ldr      r0, [pc, #0x58]
0x101c0d6c  f7f708fc    bl       #0x101b8580
0x101c0d70  0023        movs     r3, #0
0x101c0d72  1548        ldr      r0, [pc, #0x54]
0x101c0d74  1a46        mov      r2, r3
0x101c0d76  1946        mov      r1, r3
0x101c0d78  0df00afc    bl       #0x101ce590
0x101c0d7c  134c        ldr      r4, [pc, #0x4c]
0x101c0d7e  2060        str      r0, [r4]
0x101c0d80  38b9        cbnz     r0, #0x101c0d92
0x101c0d82  1348        ldr      r0, [pc, #0x4c]
0x101c0d84  0522        movs     r2, #5
0x101c0d86  1349        ldr      r1, [pc, #0x4c]
0x101c0d88  0df076fc    bl       #0x101ce678
0x101c0d8c  4ff0ff30    mov.w    r0, #-1
0x101c0d90  10bd        pop      {r4, pc}
0x101c0d92  0121        movs     r1, #1
0x101c0d94  1048        ldr      r0, [pc, #0x40]
0x101c0d96  f4f739fa    bl       #0x101b520c
0x101c0d9a  0346        mov      r3, r0
0x101c0d9c  20b1        cbz      r0, #0x101c0da8
0x101c0d9e  0522        movs     r2, #5
0x101c0da0  0e49        ldr      r1, [pc, #0x38]
0x101c0da2  0f48        ldr      r0, [pc, #0x3c]
0x101c0da4  0df068fc    bl       #0x101ce678
0x101c0da8  0e4b        ldr      r3, [pc, #0x38]
0x101c0daa  0020        movs     r0, #0
