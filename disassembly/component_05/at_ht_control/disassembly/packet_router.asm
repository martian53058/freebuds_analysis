0x100952c0  0629        cmp      r1, #6
0x100952c2  37b5        push     {r0, r1, r2, r4, r5, lr}
0x100952c4  0446        mov      r4, r0
0x100952c6  21d9        bls      #0x1009530c
0x100952c8  4378        ldrb     r3, [r0, #1]
0x100952ca  3bbb        cbnz     r3, #0x1009531c
0x100952cc  2378        ldrb     r3, [r4]
0x100952ce  072b        cmp      r3, #7
0x100952d0  28d8        bhi      #0x10095324
0x100952d2  052b        cmp      r3, #5
0x100952d4  2ad9        bls      #0x1009532c
0x100952d6  0023        movs     r3, #0
0x100952d8  0092        str      r2, [sp]
0x100952da  1946        mov      r1, r3
0x100952dc  1a46        mov      r2, r3
0x100952de  2046        mov      r0, r4
0x100952e0  fff742fc    bl       #0x10094b68
0x100952e4  0546        mov      r5, r0
0x100952e6  0028        cmp      r0, #0
0x100952e8  38d0        beq      #0x1009535c
0x100952ea  2378        ldrb     r3, [r4]
0x100952ec  062b        cmp      r3, #6
0x100952ee  3ed1        bne      #0x1009536e
0x100952f0  0023        movs     r3, #0
0x100952f2  0122        movs     r2, #1
0x100952f4  0221        movs     r1, #2
0x100952f6  8120        movs     r0, #0x81
0x100952f8  51f022fe    bl       #0x100e6f40
0x100952fc  0222        movs     r2, #2
0x100952fe  2378        ldrb     r3, [r4]
0x10095300  2149        ldr      r1, [pc, #0x84]
0x10095302  2248        ldr      r0, [pc, #0x88]
0x10095304  0095        str      r5, [sp]
0x10095306  04f0f5f8    bl       #0x100994f4
0x1009530a  04e0        b        #0x10095316
0x1009530c  0222        movs     r2, #2
0x1009530e  2049        ldr      r1, [pc, #0x80]
0x10095310  2048        ldr      r0, [pc, #0x80]
0x10095312  04f0eff8    bl       #0x100994f4
0x10095316  4ff0ff35    mov.w    r5, #-1
0x1009531a  1fe0        b        #0x1009535c
0x1009531c  4388        ldrh     r3, [r0, #2]
0x1009531e  5bba        rev16    r3, r3
0x10095320  4380        strh     r3, [r0, #2]
0x10095322  d3e7        b        #0x100952cc
0x10095324  a3f10802    sub.w    r2, r3, #8
0x10095328  022a        cmp      r2, #2
0x1009532a  26d8        bhi      #0x1009537a
0x1009532c  1a4a        ldr      r2, [pc, #0x68]
0x1009532e  1278        ldrb     r2, [r2]
0x10095330  bab1        cbz      r2, #0x10095362
0x10095332  1a48        ldr      r0, [pc, #0x68]
0x10095334  0268        ldr      r2, [r0]
0x10095336  0132        adds     r2, #1
0x10095338  0260        str      r2, [r0]
0x1009533a  a3b9        cbnz     r3, #0x10095366
0x1009533c  184a        ldr      r2, [pc, #0x60]
0x1009533e  1368        ldr      r3, [r2]
0x10095340  0133        adds     r3, #1
0x10095342  1360        str      r3, [r2]
0x10095344  4ff6ff73    movw     r3, #0xffff
0x10095348  6288        ldrh     r2, [r4, #2]
0x1009534a  9a42        cmp      r2, r3
0x1009534c  0bd1        bne      #0x10095366
0x1009534e  8a1f        subs     r2, r1, #6
0x10095350  92b2        uxth     r2, r2
0x10095352  a11d        adds     r1, r4, #6
0x10095354  0120        movs     r0, #1
0x10095356  04f073fe    bl       #0x1009a040
0x1009535a  0025        movs     r5, #0
0x1009535c  2846        mov      r0, r5
0x1009535e  03b0        add      sp, #0xc
0x10095360  30bd        pop      {r4, r5, pc}
0x10095362  002b        cmp      r3, #0
0x10095364  eed0        beq      #0x10095344
0x10095366  8a1e        subs     r2, r1, #2
0x10095368  92b2        uxth     r2, r2
0x1009536a  a11c        adds     r1, r4, #2
0x1009536c  f2e7        b        #0x10095354
0x1009536e  072b        cmp      r3, #7
0x10095370  c4d1        bne      #0x100952fc
0x10095372  0222        movs     r2, #2
0x10095374  0023        movs     r3, #0
0x10095376  1146        mov      r1, r2
0x10095378  bde7        b        #0x100952f6
0x1009537a  0222        movs     r2, #2
0x1009537c  0949        ldr      r1, [pc, #0x24]
0x1009537e  0a48        ldr      r0, [pc, #0x28]
0x10095380  04f0b8f8    bl       #0x100994f4
0x10095384  c7e7        b        #0x10095316
0x10095386  00bf        nop      
