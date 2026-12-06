0x1009eff4  4ff48063    mov.w    r3, #0x400
0x1009eff8  f0b5        push     {r4, r5, r6, r7, lr}
0x1009effa  2c4c        ldr      r4, [pc, #0xb0]
0x1009effc  0022        movs     r2, #0
0x1009effe  0546        mov      r5, r0
0x1009f000  0e46        mov      r6, r1
0x1009f002  2046        mov      r0, r4
0x1009f004  1946        mov      r1, r3
0x1009f006  87b0        sub      sp, #0x1c
0x1009f008  1ff0adfd    bl       #0x100beb66
0x1009f00c  284b        ldr      r3, [pc, #0xa0]
0x1009f00e  1b68        ldr      r3, [r3]
0x1009f010  a3f1aa02    sub.w    r2, r3, #0xaa
0x1009f014  022a        cmp      r2, #2
0x1009f016  0ad9        bls      #0x1009f02e
0x1009f018  40f22d12    movw     r2, #0x12d
0x1009f01c  2549        ldr      r1, [pc, #0x94]
0x1009f01e  2648        ldr      r0, [pc, #0x98]
0x1009f020  faf768fa    bl       #0x100994f4
0x1009f024  4ff0ff35    mov.w    r5, #-1
0x1009f028  2846        mov      r0, r5
0x1009f02a  07b0        add      sp, #0x1c
0x1009f02c  f0bd        pop      {r4, r5, r6, r7, pc}
0x1009f02e  2349        ldr      r1, [pc, #0x8c]
0x1009f030  51f82270    ldr.w    r7, [r1, r2, lsl #2]
0x1009f034  27b9        cbnz     r7, #0x1009f040
0x1009f036  40f22d12    movw     r2, #0x12d
0x1009f03a  1e49        ldr      r1, [pc, #0x78]
0x1009f03c  2048        ldr      r0, [pc, #0x80]
0x1009f03e  efe7        b        #0x1009f020
0x1009f040  3346        mov      r3, r6
0x1009f042  2a46        mov      r2, r5
0x1009f044  4ff48061    mov.w    r1, #0x400
0x1009f048  2046        mov      r0, r4
0x1009f04a  b847        blx      r7
0x1009f04c  94f90530    ldrsb.w  r3, [r4, #5]
0x1009f050  0546        mov      r5, r0
0x1009f052  0493        str      r3, [sp, #0x10]
0x1009f054  94f90430    ldrsb.w  r3, [r4, #4]
0x1009f058  40f22d12    movw     r2, #0x12d
0x1009f05c  0393        str      r3, [sp, #0xc]
0x1009f05e  94f90330    ldrsb.w  r3, [r4, #3]
0x1009f062  1849        ldr      r1, [pc, #0x60]
0x1009f064  0293        str      r3, [sp, #8]
0x1009f066  94f90230    ldrsb.w  r3, [r4, #2]
0x1009f06a  1748        ldr      r0, [pc, #0x5c]
0x1009f06c  0193        str      r3, [sp, #4]
0x1009f06e  94f90130    ldrsb.w  r3, [r4, #1]
0x1009f072  0093        str      r3, [sp]
0x1009f074  94f90030    ldrsb.w  r3, [r4]
0x1009f078  faf73cfa    bl       #0x100994f4
0x1009f07c  94f90b30    ldrsb.w  r3, [r4, #0xb]
0x1009f080  40f22d12    movw     r2, #0x12d
0x1009f084  0493        str      r3, [sp, #0x10]
0x1009f086  94f90a30    ldrsb.w  r3, [r4, #0xa]
0x1009f08a  0e49        ldr      r1, [pc, #0x38]
0x1009f08c  0393        str      r3, [sp, #0xc]
0x1009f08e  94f90930    ldrsb.w  r3, [r4, #9]
0x1009f092  0e48        ldr      r0, [pc, #0x38]
0x1009f094  0293        str      r3, [sp, #8]
0x1009f096  94f90830    ldrsb.w  r3, [r4, #8]
0x1009f09a  0193        str      r3, [sp, #4]
0x1009f09c  94f90730    ldrsb.w  r3, [r4, #7]
0x1009f0a0  0093        str      r3, [sp]
0x1009f0a2  94f90630    ldrsb.w  r3, [r4, #6]
0x1009f0a6  faf725fa    bl       #0x100994f4
0x1009f0aa  bde7        b        #0x1009f028
0x1009f0ac  365d        ldrb     r6, [r6, r4]
0x1009f0ae  0020        movs     r0, #0
0x1009f0b0  2c11        asrs     r4, r5, #4
0x1009f0b2  0020        movs     r0, #0
0x1009f0b4  1121        movs     r1, #0x11
0x1009f0b6  0300        movs     r3, r0
0x1009f0b8  b604        lsls     r6, r6, #0x12
0x1009f0ba  00ff3861    veor     d6, d0, d24
0x1009f0be  0020        movs     r0, #0
0x1009f0c0  e304        lsls     r3, r4, #0x13
0x1009f0c2  00ff4621    vrhadd.u8 q1, q0, q3
0x1009f0c6  0300        movs     r3, r0
0x1009f0c8  1505        lsls     r5, r2, #0x14
