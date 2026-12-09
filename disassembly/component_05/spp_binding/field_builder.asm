10160f4c 2de9f041 push.w   {r4, r5, r6, r7, r8, lr}
10160f50 0e46     mov      r6, r1
10160f52 0446     mov      r4, r0
10160f54 a0b1     cbz      r0, #0x10160f80
10160f56 99b1     cbz      r1, #0x10160f80
10160f58 4268     ldr      r2, [r0, #4]
10160f5a 4188     ldrh     r1, [r0, #2]
10160f5c 0078     ldrb     r0, [r0]
10160f5e e0f780f9 bl       #0x10141262
10160f62 0546     mov      r5, r0
10160f64 60b1     cbz      r0, #0x10160f80
10160f66 012e     cmp      r6, #1
10160f68 18d0     beq      #0x10160f9c
10160f6a 4ff00108 mov.w    r8, #1
10160f6e e268     ldr      r2, [r4, #0xc]
10160f70 6189     ldrh     r1, [r4, #0xa]
10160f72 207a     ldrb     r0, [r4, #8]
10160f74 e0f775f9 bl       #0x10141262
10160f78 20b9     cbnz     r0, #0x10160f84
10160f7a 2846     mov      r0, r5
10160f7c e0f794fa bl       #0x101414a8
10160f80 0025     movs     r5, #0
10160f82 0be0     b        #0x10160f9c
10160f84 0146     mov      r1, r0
10160f86 08f10108 add.w    r8, r8, #1
10160f8a 2846     mov      r0, r5
10160f8c e0f79bfa bl       #0x101414c6
10160f90 5ffa88f3 uxtb.w   r3, r8
10160f94 9e42     cmp      r6, r3
10160f96 04f10804 add.w    r4, r4, #8
10160f9a e8d8     bhi      #0x10160f6e
10160f9c 2846     mov      r0, r5
10160f9e bde8f081 pop.w    {r4, r5, r6, r7, r8, pc}
10160fa2 0000     movs     r0, r0
