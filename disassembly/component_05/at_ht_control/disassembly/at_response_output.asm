0x1009f19c  73b5        push     {r0, r1, r4, r5, r6, lr}
0x1009f19e  0446        mov      r4, r0
0x1009f1a0  0d46        mov      r5, r1
0x1009f1a2  71b9        cbnz     r1, #0x1009f1c2
0x1009f1a4  a8b1        cbz      r0, #0x1009f1d2
0x1009f1a6  0e46        mov      r6, r1
0x1009f1a8  2046        mov      r0, r4
0x1009f1aa  1cf0ebfd    bl       #0x100bbd84
0x1009f1ae  0023        movs     r3, #0
0x1009f1b0  2246        mov      r2, r4
0x1009f1b2  0093        str      r3, [sp]
0x1009f1b4  3146        mov      r1, r6
0x1009f1b6  0346        mov      r3, r0
0x1009f1b8  2846        mov      r0, r5
0x1009f1ba  fff789ff    bl       #0x1009f0d0
0x1009f1be  02b0        add      sp, #8
0x1009f1c0  70bd        pop      {r4, r5, r6, pc}
0x1009f1c2  0846        mov      r0, r1
0x1009f1c4  1cf0defd    bl       #0x100bbd84
0x1009f1c8  0646        mov      r6, r0
0x1009f1ca  002c        cmp      r4, #0
0x1009f1cc  ecd1        bne      #0x1009f1a8
0x1009f1ce  2046        mov      r0, r4
0x1009f1d0  ede7        b        #0x1009f1ae
0x1009f1d2  4ff0ff30    mov.w    r0, #-1
0x1009f1d6  f2e7        b        #0x1009f1be
0x1009f1d8  38b5        push     {r3, r4, r5, lr}
0x1009f1da  0546        mov      r5, r0
0x1009f1dc  0846        mov      r0, r1
0x1009f1de  0c46        mov      r4, r1
0x1009f1e0  1cf0d0fd    bl       #0x100bbd84
0x1009f1e4  431e        subs     r3, r0, #1
0x1009f1e6  0020        movs     r0, #0
0x1009f1e8  2344        add      r3, r4
0x1009f1ea  a342        cmp      r3, r4
0x1009f1ec  08d3        blo      #0x1009f200
0x1009f1ee  93f90010    ldrsb.w  r1, [r3]
0x1009f1f2  a1f10902    sub.w    r2, r1, #9
0x1009f1f6  d2b2        uxtb     r2, r2
0x1009f1f8  012a        cmp      r2, #1
0x1009f1fa  0ed9        bls      #0x1009f21a
0x1009f1fc  0d29        cmp      r1, #0xd
0x1009f1fe  0cd0        beq      #0x1009f21a
0x1009f200  2146        mov      r1, r4
0x1009f202  2846        mov      r0, r5
0x1009f204  47f0f8fc    bl       #0x100e6bf8
0x1009f208  0446        mov      r4, r0
0x1009f20a  48b1        cbz      r0, #0x1009f220
0x1009f20c  0021        movs     r1, #0
0x1009f20e  0848        ldr      r0, [pc, #0x20]
0x1009f210  fff7c4ff    bl       #0x1009f19c
0x1009f214  4ff0ff30    mov.w    r0, #-1
0x1009f218  38bd        pop      {r3, r4, r5, pc}
0x1009f21a  03f80109    strb     r0, [r3], #-1
0x1009f21e  e4e7        b        #0x1009f1ea
0x1009f220  47f03efd    bl       #0x100e6ca0
0x1009f224  0028        cmp      r0, #0
0x1009f226  f7d0        beq      #0x1009f218
0x1009f228  2146        mov      r1, r4
0x1009f22a  0248        ldr      r0, [pc, #8]
0x1009f22c  f0e7        b        #0x1009f210
0x1009f22e  00bf        nop      
0x1009f230  1327        movs     r7, #0x13
0x1009f232  0020        movs     r0, #0
0x1009f234  3327        movs     r7, #0x33
0x1009f236  0020        movs     r0, #0
0x1009f238  37b5        push     {r0, r1, r2, r4, r5, lr}
0x1009f23a  1d46        mov      r5, r3
0x1009f23c  1446        mov      r4, r2
0x1009f23e  1ab9        cbnz     r2, #0x1009f248
0x1009f240  80b9        cbnz     r0, #0x1009f264
0x1009f242  4ff0ff30    mov.w    r0, #-1
0x1009f246  0be0        b        #0x1009f260
0x1009f248  002b        cmp      r3, #0
0x1009f24a  fad0        beq      #0x1009f242
0x1009f24c  70b9        cbnz     r0, #0x1009f26c
0x1009f24e  0146        mov      r1, r0
0x1009f250  0023        movs     r3, #0
0x1009f252  0246        mov      r2, r0
0x1009f254  0093        str      r3, [sp]
0x1009f256  2046        mov      r0, r4
0x1009f258  0b46        mov      r3, r1
0x1009f25a  2946        mov      r1, r5
0x1009f25c  fff738ff    bl       #0x1009f0d0
0x1009f260  03b0        add      sp, #0xc
0x1009f262  30bd        pop      {r4, r5, pc}
0x1009f264  0029        cmp      r1, #0
0x1009f266  ecd0        beq      #0x1009f242
0x1009f268  1546        mov      r5, r2
0x1009f26a  f1e7        b        #0x1009f250
0x1009f26c  0029        cmp      r1, #0
0x1009f26e  efd1        bne      #0x1009f250
0x1009f270  e7e7        b        #0x1009f242
0x1009f272  0000        movs     r0, r0
0x1009f274  2de9f04f    push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0x1009f278  ac4b        ldr      r3, [pc, #0x2b0]
0x1009f27a  95b0        sub      sp, #0x54
0x1009f27c  0c46        mov      r4, r1
0x1009f27e  1b68        ldr      r3, [r3]
0x1009f280  1393        str      r3, [sp, #0x4c]
0x1009f282  4ff00003    mov.w    r3, #0
0x1009f286  0546        mov      r5, r0
0x1009f288  d0b9        cbnz     r0, #0x1009f2c0
0x1009f28a  4ff4af73    mov.w    r3, #0x15e
0x1009f28e  40f22d12    movw     r2, #0x12d
0x1009f292  a749        ldr      r1, [pc, #0x29c]
0x1009f294  a748        ldr      r0, [pc, #0x29c]
0x1009f296  faf72df9    bl       #0x100994f4
0x1009f29a  a748        ldr      r0, [pc, #0x29c]
