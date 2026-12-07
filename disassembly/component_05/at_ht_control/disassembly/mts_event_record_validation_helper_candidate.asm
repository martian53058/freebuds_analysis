0x1009676c  f0b5        push     {r4, r5, r6, r7, lr}
0x1009676e  0b46        mov      r3, r1
0x10096770  0546        mov      r5, r0
0x10096772  85b0        sub      sp, #0x14
0x10096774  48b9        cbnz     r0, #0x1009678a
0x10096776  0246        mov      r2, r0
0x10096778  3a49        ldr      r1, [pc, #0xe8]
0x1009677a  3b48        ldr      r0, [pc, #0xec]
0x1009677c  02f0bafe    bl       #0x100994f4
0x10096780  4ff0ff35    mov.w    r5, #-1
0x10096784  2846        mov      r0, r5
0x10096786  05b0        add      sp, #0x14
0x10096788  f0bd        pop      {r4, r5, r6, r7, pc}
0x1009678a  0846        mov      r0, r1
0x1009678c  0391        str      r1, [sp, #0xc]
0x1009678e  00f017fa    bl       #0x10096bc0
0x10096792  039b        ldr      r3, [sp, #0xc]
0x10096794  0446        mov      r4, r0
0x10096796  18b9        cbnz     r0, #0x100967a0
0x10096798  0246        mov      r2, r0
0x1009679a  3249        ldr      r1, [pc, #0xc8]
0x1009679c  3348        ldr      r0, [pc, #0xcc]
0x1009679e  ede7        b        #0x1009677c
0x100967a0  406a        ldr      r0, [r0, #0x24]
0x100967a2  fff725ff    bl       #0x100965f0
0x100967a6  2146        mov      r1, r4
0x100967a8  2846        mov      r0, r5
0x100967aa  fef7b9f8    bl       #0x10094920
0x100967ae  e8b1        cbz      r0, #0x100967ec
0x100967b0  0025        movs     r5, #0
0x100967b2  0576        strb     r5, [r0, #0x18]
0x100967b4  2046        mov      r0, r4
0x100967b6  a76b        ldr      r7, [r4, #0x38]
0x100967b8  fff790fe    bl       #0x100964dc
0x100967bc  a66b        ldr      r6, [r4, #0x38]
0x100967be  002e        cmp      r6, #0
0x100967c0  3dd0        beq      #0x1009683e
0x100967c2  b742        cmp      r7, r6
0x100967c4  33d0        beq      #0x1009682e
0x100967c6  2a46        mov      r2, r5
0x100967c8  1321        movs     r1, #0x13
0x100967ca  2046        mov      r0, r4
0x100967cc  fff7bcfe    bl       #0x10096548
0x100967d0  0546        mov      r5, r0
0x100967d2  606a        ldr      r0, [r4, #0x24]
0x100967d4  1ef0e6ff    bl       #0x100b57a4
0x100967d8  d4e7        b        #0x10096784
0x100967da  e369        ldr      r3, [r4, #0x1c]
0x100967dc  5a68        ldr      r2, [r3, #4]
0x100967de  42b9        cbnz     r2, #0x100967f2
0x100967e0  94f85230    ldrb.w   r3, [r4, #0x52]
0x100967e4  1f49        ldr      r1, [pc, #0x7c]
0x100967e6  2248        ldr      r0, [pc, #0x88]
0x100967e8  02f084fe    bl       #0x100994f4
0x100967ec  4ff0ff35    mov.w    r5, #-1
0x100967f0  efe7        b        #0x100967d2
0x100967f2  2046        mov      r0, r4
0x100967f4  00f0d0f8    bl       #0x10096998
0x100967f8  0246        mov      r2, r0
0x100967fa  20b9        cbnz     r0, #0x10096806
0x100967fc  94f85230    ldrb.w   r3, [r4, #0x52]
0x10096800  1c49        ldr      r1, [pc, #0x70]
0x10096802  1d48        ldr      r0, [pc, #0x74]
0x10096804  24e0        b        #0x10096850
0x10096806  e369        ldr      r3, [r4, #0x1c]
0x10096808  2046        mov      r0, r4
0x1009680a  5b68        ldr      r3, [r3, #4]
