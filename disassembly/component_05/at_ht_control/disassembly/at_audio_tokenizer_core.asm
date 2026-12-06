0x100bbe74  f0b5        push     {r4, r5, r6, r7, lr}
0x100bbe76  08b9        cbnz     r0, #0x100bbe7c
0x100bbe78  1068        ldr      r0, [r2]
0x100bbe7a  88b1        cbz      r0, #0x100bbea0
0x100bbe7c  0446        mov      r4, r0
0x100bbe7e  0f46        mov      r7, r1
0x100bbe80  2046        mov      r0, r4
0x100bbe82  14f8015b    ldrb     r5, [r4], #1
0x100bbe86  17f8016b    ldrb     r6, [r7], #1
0x100bbe8a  1eb9        cbnz     r6, #0x100bbe94
0x100bbe8c  65b9        cbnz     r5, #0x100bbea8
0x100bbe8e  2846        mov      r0, r5
0x100bbe90  1560        str      r5, [r2]
0x100bbe92  05e0        b        #0x100bbea0
0x100bbe94  b542        cmp      r5, r6
0x100bbe96  f6d1        bne      #0x100bbe86
0x100bbe98  002b        cmp      r3, #0
0x100bbe9a  f0d1        bne      #0x100bbe7e
0x100bbe9c  1460        str      r4, [r2]
0x100bbe9e  0370        strb     r3, [r0]
0x100bbea0  f0bd        pop      {r4, r5, r6, r7, pc}
0x100bbea2  1c46        mov      r4, r3
0x100bbea4  0ce0        b        #0x100bbec0
0x100bbea6  15b9        cbnz     r5, #0x100bbeae
0x100bbea8  0e46        mov      r6, r1
0x100bbeaa  14f8013b    ldrb     r3, [r4], #1
0x100bbeae  16f8015b    ldrb     r5, [r6], #1
0x100bbeb2  ab42        cmp      r3, r5
0x100bbeb4  f7d1        bne      #0x100bbea6
0x100bbeb6  002b        cmp      r3, #0
0x100bbeb8  f3d0        beq      #0x100bbea2
0x100bbeba  0023        movs     r3, #0
0x100bbebc  04f8013c    strb     r3, [r4, #-0x1]
0x100bbec0  1460        str      r4, [r2]
0x100bbec2  ede7        b        #0x100bbea0
0x100bbec4  0123        movs     r3, #1
0x100bbec6  fff7d5bf    b.w      #0x100bbe74
0x100bbeca  0000        movs     r0, r0
0x100bbecc  012b        cmp      r3, #1
0x100bbece  2de9f047    push.w   {r4, r5, r6, r7, r8, sb, sl, lr}
0x100bbed2  8046        mov      r8, r0
