0x10188288  2de9f04f    push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0x1018828c  704b        ldr      r3, [pc, #0x1c0]
0x1018828e  8246        mov      sl, r0
0x10188290  1d78        ldrb     r5, [r3]
0x10188292  85b0        sub      sp, #0x14
0x10188294  002d        cmp      r5, #0
0x10188296  6cd1        bne      #0x10188372
0x10188298  f122        movs     r2, #0xf1
0x1018829a  6e4b        ldr      r3, [pc, #0x1b8]
0x1018829c  93f80080    ldrb.w   r8, [r3]
0x101882a0  6d4b        ldr      r3, [pc, #0x1b4]
0x101882a2  02fb0838    mla      r8, r2, r8, r3
0x101882a6  46f0c3f8    bl       #0x101ce430
0x101882aa  2023        movs     r3, #0x20
0x101882ac  0746        mov      r7, r0
0x101882ae  0391        str      r1, [sp, #0xc]
0x101882b0  4046        mov      r0, r8
0x101882b2  1946        mov      r1, r3
0x101882b4  694a        ldr      r2, [pc, #0x1a4]
0x101882b6  46f0f7f9    bl       #0x101ce6a8
0x101882ba  a0b1        cbz      r0, #0x101882e6
0x101882bc  2a46        mov      r2, r5
0x101882be  6849        ldr      r1, [pc, #0x1a0]
0x101882c0  6848        ldr      r0, [pc, #0x1a0]
0x101882c2  46f0d9f9    bl       #0x101ce678
0x101882c6  634c        ldr      r4, [pc, #0x18c]
0x101882c8  2378        ldrb     r3, [r4]
0x101882ca  0133        adds     r3, #1
0x101882cc  dbb2        uxtb     r3, r3
0x101882ce  2370        strb     r3, [r4]
0x101882d0  33b1        cbz      r3, #0x101882e0
0x101882d2  5246        mov      r2, sl
0x101882d4  2946        mov      r1, r5
0x101882d6  6048        ldr      r0, [pc, #0x180]
0x101882d8  fff74afd    bl       #0x10187d70
0x101882dc  0023        movs     r3, #0
0x101882de  2370        strb     r3, [r4]
0x101882e0  05b0        add      sp, #0x14
0x101882e2  bde8f08f    pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0x101882e6  0546        mov      r5, r0
0x101882e8  5f4e        ldr      r6, [pc, #0x17c]
0x101882ea  dff87091    ldr.w    sb, [pc, #0x170]
0x101882ee  dff89cb1    ldr.w    fp, [pc, #0x19c]
0x101882f2  08f12004    add.w    r4, r8, #0x20
0x101882f6  99f80320    ldrb.w   r2, [sb, #3]
0x101882fa  99f80230    ldrb.w   r3, [sb, #2]
0x101882fe  43ea0223    orr.w    r3, r3, r2, lsl #8
0x10188302  b289        ldrh     r2, [r6, #0xc]
0x10188304  1342        tst      r3, r2
0x10188306  0ed0        beq      #0x10188326
0x10188308  3269        ldr      r2, [r6, #0x10]
0x1018830a  62b1        cbz      r2, #0x10188326
0x1018830c  337d        ldrb     r3, [r6, #0x14]
0x1018830e  53b1        cbz      r3, #0x10188326
0x10188310  1946        mov      r1, r3
0x10188312  2046        mov      r0, r4
0x10188314  46f0c8f9    bl       #0x101ce6a8
0x10188318  40b3        cbz      r0, #0x1018836c
0x1018831a  0022        movs     r2, #0
0x1018831c  5946        mov      r1, fp
0x1018831e  3378        ldrb     r3, [r6]
0x10188320  5248        ldr      r0, [pc, #0x148]
0x10188322  46f0a9f9    bl       #0x101ce678
0x10188326  0135        adds     r5, #1
0x10188328  042d        cmp      r5, #4
0x1018832a  06f11806    add.w    r6, r6, #0x18
0x1018832e  e2d1        bne      #0x101882f6
0x10188330  46f07ef8    bl       #0x101ce430
0x10188334  039b        ldr      r3, [sp, #0xc]
0x10188336  c21b        subs     r2, r0, r7
0x10188338  61eb0301    sbc.w    r1, r1, r3
0x1018833c  40f2e933    movw     r3, #0x3e9
0x10188340  9a42        cmp      r2, r3
0x10188342  a4eb0804    sub.w    r4, r4, r8
0x10188346  71f10003    sbcs     r3, r1, #0
0x1018834a  1046        mov      r0, r2
0x1018834c  a5b2        uxth     r5, r4
0x1018834e  bad3        blo      #0x101882c6
0x10188350  99f80320    ldrb.w   r2, [sb, #3]
0x10188354  99f80230    ldrb.w   r3, [sb, #2]
0x10188358  4549        ldr      r1, [pc, #0x114]
0x1018835a  43ea0223    orr.w    r3, r3, r2, lsl #8
0x1018835e  0022        movs     r2, #0
0x10188360  0190        str      r0, [sp, #4]
0x10188362  4448        ldr      r0, [pc, #0x110]
0x10188364  0095        str      r5, [sp]
0x10188366  46f087f9    bl       #0x101ce678
0x1018836a  ace7        b        #0x101882c6
0x1018836c  337d        ldrb     r3, [r6, #0x14]
0x1018836e  1c44        add      r4, r3
0x10188370  d9e7        b        #0x10188326
0x10188372  012d        cmp      r5, #1
0x10188374  63d1        bne      #0x1018843e
0x10188376  f122        movs     r2, #0xf1
0x10188378  364b        ldr      r3, [pc, #0xd8]
0x1018837a  93f80080    ldrb.w   r8, [r3]
0x1018837e  364b        ldr      r3, [pc, #0xd8]
0x10188380  02fb0838    mla      r8, r2, r8, r3
0x10188384  46f054f8    bl       #0x101ce430
0x10188388  0e23        movs     r3, #0xe
0x1018838a  0746        mov      r7, r0
0x1018838c  0391        str      r1, [sp, #0xc]
0x1018838e  4046        mov      r0, r8
0x10188390  1946        mov      r1, r3
0x10188392  394a        ldr      r2, [pc, #0xe4]
0x10188394  46f088f9    bl       #0x101ce6a8
0x10188398  30b1        cbz      r0, #0x101883a8
0x1018839a  0022        movs     r2, #0
0x1018839c  3049        ldr      r1, [pc, #0xc0]
0x1018839e  3748        ldr      r0, [pc, #0xdc]
0x101883a0  46f06af9    bl       #0x101ce678
0x101883a4  0025        movs     r5, #0
0x101883a6  8ee7        b        #0x101882c6
