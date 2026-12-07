0x1017cf44  83b5        push     {r0, r1, r7, lr}
0x1017cf46  654b        ldr      r3, [pc, #0x194]
0x1017cf48  654e        ldr      r6, [pc, #0x194]
0x1017cf4a  1b68        ldr      r3, [r3]
0x1017cf4c  0193        str      r3, [sp, #4]
0x1017cf4e  4ff00003    mov.w    r3, #0
0x1017cf52  51f019fb    bl       #0x101ce588
0x1017cf56  634f        ldr      r7, [pc, #0x18c]
0x1017cf58  42f21072    movw     r2, #0x2710
0x1017cf5c  6946        mov      r1, sp
0x1017cf5e  2c20        movs     r0, #0x2c
0x1017cf60  51f06afb    bl       #0x101ce638
0x1017cf64  0028        cmp      r0, #0
0x1017cf66  53d0        beq      #0x1017d010
0x1017cf68  d9f746fc    bl       #0x101567f8
0x1017cf6c  3b78        ldrb     r3, [r7]
0x1017cf6e  4278        ldrb     r2, [r0, #1]
0x1017cf70  5d4c        ldr      r4, [pc, #0x174]
0x1017cf72  1343        orrs     r3, r2
0x1017cf74  1cd0        beq      #0x1017cfb0
0x1017cf76  0023        movs     r3, #0
0x1017cf78  2380        strh     r3, [r4]
0x1017cf7a  3b78        ldrb     r3, [r7]
0x1017cf7c  002b        cmp      r3, #0
0x1017cf7e  ebd1        bne      #0x1017cf58
0x1017cf80  fef730f8    bl       #0x1017afe4
0x1017cf84  0128        cmp      r0, #1
0x1017cf86  e7d0        beq      #0x1017cf58
0x1017cf88  fff77cff    bl       #0x1017ce84
0x1017cf8c  0028        cmp      r0, #0
0x1017cf8e  e3d0        beq      #0x1017cf58
0x1017cf90  6846        mov      r0, sp
0x1017cf92  fef7e3f9    bl       #0x1017b35c
0x1017cf96  0028        cmp      r0, #0
0x1017cf98  ded1        bne      #0x1017cf58
0x1017cf9a  9df80040    ldrb.w   r4, [sp]
0x1017cf9e  082c        cmp      r4, #8
0x1017cfa0  0fd9        bls      #0x1017cfc2
0x1017cfa2  2346        mov      r3, r4
0x1017cfa4  0122        movs     r2, #1
0x1017cfa6  3146        mov      r1, r6
0x1017cfa8  5048        ldr      r0, [pc, #0x140]
0x1017cfaa  51f065fb    bl       #0x101ce678
0x1017cfae  d3e7        b        #0x1017cf58
0x1017cfb0  d2f774f9    bl       #0x1014f29c
0x1017cfb4  0028        cmp      r0, #0
0x1017cfb6  ded1        bne      #0x1017cf76
0x1017cfb8  2388        ldrh     r3, [r4]
0x1017cfba  132b        cmp      r3, #0x13
0x1017cfbc  ddd8        bhi      #0x1017cf7a
0x1017cfbe  0133        adds     r3, #1
0x1017cfc0  dae7        b        #0x1017cf78
0x1017cfc2  9df80130    ldrb.w   r3, [sp, #1]
0x1017cfc6  0f2b        cmp      r3, #0xf
0x1017cfc8  c6d9        bls      #0x1017cf58
0x1017cfca  494b        ldr      r3, [pc, #0x124]
0x1017cfcc  2046        mov      r0, r4
0x1017cfce  1d68        ldr      r5, [r3]
0x1017cfd0  fef7e0fa    bl       #0x1017b594
0x1017cfd4  0028        cmp      r0, #0
0x1017cfd6  bfd1        bne      #0x1017cf58
0x1017cfd8  2346        mov      r3, r4
0x1017cfda  0122        movs     r2, #1
0x1017cfdc  4549        ldr      r1, [pc, #0x114]
0x1017cfde  4648        ldr      r0, [pc, #0x118]
0x1017cfe0  51f04afb    bl       #0x101ce678
0x1017cfe4  042c        cmp      r4, #4
0x1017cfe6  0ad1        bne      #0x1017cffe
0x1017cfe8  0120        movs     r0, #1
0x1017cfea  fbf775fe    bl       #0x10178cd8
0x1017cfee  0128        cmp      r0, #1
0x1017cff0  0246        mov      r2, r0
0x1017cff2  04d1        bne      #0x1017cffe
0x1017cff4  4149        ldr      r1, [pc, #0x104]
0x1017cff6  4248        ldr      r0, [pc, #0x108]
0x1017cff8  51f03efb    bl       #0x101ce678
0x1017cffc  ace7        b        #0x1017cf58
0x1017cffe  291e        subs     r1, r5, #0
0x1017d000  4ff00302    mov.w    r2, #3
0x1017d004  18bf        it       ne
0x1017d006  0121        movne    r1, #1
0x1017d008  2046        mov      r0, r4
0x1017d00a  fff755f8    bl       #0x1017c0b8
0x1017d00e  a3e7        b        #0x1017cf58
0x1017d010  9df80040    ldrb.w   r4, [sp]
0x1017d014  082c        cmp      r4, #8
0x1017d016  5cd8        bhi      #0x1017d0d2
0x1017d018  354b        ldr      r3, [pc, #0xd4]
0x1017d01a  1d68        ldr      r5, [r3]
0x1017d01c  d9f7ecfb    bl       #0x101567f8
0x1017d020  90f80080    ldrb.w   r8, [r0]
0x1017d024  b8f1000f    cmp.w    r8, #0
0x1017d028  03d0        beq      #0x1017d032
0x1017d02a  0122        movs     r2, #1
0x1017d02c  3549        ldr      r1, [pc, #0xd4]
0x1017d02e  3648        ldr      r0, [pc, #0xd8]
0x1017d030  e2e7        b        #0x1017cff8
0x1017d032  364a        ldr      r2, [pc, #0xd8]
0x1017d034  0121        movs     r1, #1
0x1017d036  1378        ldrb     r3, [r2]
0x1017d038  2046        mov      r0, r4
0x1017d03a  43f00203    orr      r3, r3, #2
0x1017d03e  1370        strb     r3, [r2]
0x1017d040  fef76cfb    bl       #0x1017b71c
0x1017d044  10b9        cbnz     r0, #0x1017d04c
0x1017d046  fef7c5f9    bl       #0x1017b3d4
0x1017d04a  85e7        b        #0x1017cf58
0x1017d04c  003d        subs     r5, #0
0x1017d04e  18bf        it       ne
0x1017d050  0125        movne    r5, #1
0x1017d052  052c        cmp      r4, #5
0x1017d054  1ed1        bne      #0x1017d094
0x1017d056  4146        mov      r1, r8
0x1017d058  2d48        ldr      r0, [pc, #0xb4]
0x1017d05a  bef790fb    bl       #0x1013b77e
0x1017d05e  0128        cmp      r0, #1
0x1017d060  0446        mov      r4, r0
0x1017d062  f0d1        bne      #0x1017d046
0x1017d064  51f03cfc    bl       #0x101ce8e0
0x1017d068  0146        mov      r1, r0
0x1017d06a  0028        cmp      r0, #0
0x1017d06c  ebd1        bne      #0x1017d046
0x1017d06e  0222        movs     r2, #2
0x1017d070  2846        mov      r0, r5
0x1017d072  fef7a9fc    bl       #0x1017b9c8
0x1017d076  0146        mov      r1, r0
0x1017d078  28b1        cbz      r0, #0x1017d086
0x1017d07a  2246        mov      r2, r4
0x1017d07c  2149        ldr      r1, [pc, #0x84]
0x1017d07e  2548        ldr      r0, [pc, #0x94]
0x1017d080  51f0fafa    bl       #0x101ce678
0x1017d084  dfe7        b        #0x1017d046
0x1017d086  2248        ldr      r0, [pc, #0x88]
0x1017d088  bef740fc    bl       #0x1013b90c
0x1017d08c  2246        mov      r2, r4
0x1017d08e  1b49        ldr      r1, [pc, #0x6c]
0x1017d090  2148        ldr      r0, [pc, #0x84]
0x1017d092  f5e7        b        #0x1017d080
0x1017d094  64b1        cbz      r4, #0x1017d0b0
0x1017d096  0222        movs     r2, #2
0x1017d098  2146        mov      r1, r4
0x1017d09a  2846        mov      r0, r5
0x1017d09c  fef794fc    bl       #0x1017b9c8
0x1017d0a0  68b1        cbz      r0, #0x1017d0be
0x1017d0a2  2346        mov      r3, r4
0x1017d0a4  0122        movs     r2, #1
0x1017d0a6  3146        mov      r1, r6
0x1017d0a8  1c48        ldr      r0, [pc, #0x70]
0x1017d0aa  51f0e5fa    bl       #0x101ce678
0x1017d0ae  cae7        b        #0x1017d046
0x1017d0b0  2146        mov      r1, r4
0x1017d0b2  1748        ldr      r0, [pc, #0x5c]
0x1017d0b4  bef763fb    bl       #0x1013b77e
0x1017d0b8  0128        cmp      r0, #1
0x1017d0ba  ecd0        beq      #0x1017d096
0x1017d0bc  c3e7        b        #0x1017d046
0x1017d0be  1cb9        cbnz     r4, #0x1017d0c8
0x1017d0c0  2146        mov      r1, r4
0x1017d0c2  1348        ldr      r0, [pc, #0x4c]
