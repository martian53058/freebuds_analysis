0x100e43a4  097a        ldrb     r1, [r1, #8]
0x100e43a6  dded083a    vldr     s7, [sp, #0x20]
0x100e43aa  27eea46a    vmul.f32 s12, s15, s9
0x100e43ae  67eee56a    vnmul.f32 s13, s15, s11
0x100e43b2  27eec37a    vnmul.f32 s14, s15, s6
0x100e43b6  67eea27a    vmul.f32 s15, s15, s5
0x100e43ba  9ded0a4a    vldr     s8, [sp, #0x28]
0x100e43be  a5eea36a    vfma.f32 s12, s11, s7
0x100e43c2  e4eea36a    vfma.f32 s13, s9, s7
0x100e43c6  a2eea37a    vfma.f32 s14, s5, s7
0x100e43ca  e3ee237a    vfma.f32 s15, s6, s7
0x100e43ce  9ded0b5a    vldr     s10, [sp, #0x2c]
0x100e43d2  bde83040    pop.w    {r4, r5, lr}
0x100e43d6  a4ee226a    vfma.f32 s12, s8, s5
0x100e43da  e4ee036a    vfma.f32 s13, s8, s6
0x100e43de  a4ee657a    vfms.f32 s14, s8, s11
0x100e43e2  e4ee647a    vfms.f32 s15, s8, s9
0x100e43e6  a5ee036a    vfma.f32 s12, s10, s6
0x100e43ea  e5ee626a    vfms.f32 s13, s10, s5
0x100e43ee  a5ee247a    vfma.f32 s14, s10, s9
0x100e43f2  e5ee657a    vfms.f32 s15, s10, s11
0x100e43f6  80ed006a    vstr     s12, [r0]
0x100e43fa  c0ed016a    vstr     s13, [r0, #4]
0x100e43fe  80ed027a    vstr     s14, [r0, #8]
0x100e4402  c0ed037a    vstr     s15, [r0, #0xc]
0x100e4406  04b0        add      sp, #0x10
0x100e4408  7047        bx       lr
0x100e440a  0000        movs     r0, r0
0x100e440c  00b5        push     {lr}
0x100e440e  2ded088b    vpush    {d8, d9, d10, d11}
0x100e4412  85b0        sub      sp, #0x14
0x100e4414  0df1100c    add.w    ip, sp, #0x10
0x100e4418  0ce90f00    stmdb    ip, {r0, r1, r2, r3}
0x100e441c  9ded029a    vldr     s18, [sp, #8]
0x100e4420  dded038a    vldr     s17, [sp, #0xc]
0x100e4424  29ee09aa    vmul.f32 s20, s18, s18
0x100e4428  9ded018a    vldr     s16, [sp, #4]
0x100e442c  9ded00ba    vldr     s22, [sp]
0x100e4430  69ee287a    vmul.f32 s15, s18, s17
0x100e4434  f0ee4a6a    vmov.f32 s13, s20
0x100e4438  f7ee009a    vmov.f32 s19, #1.000000e+00
0x100e443c  ebee087a    vfma.f32 s15, s22, s16
0x100e4440  e8ee086a    vfma.f32 s13, s16, s16
0x100e4444  f0ee00ba    vmov.f32 s23, #2.000000e+00
0x100e4448  b0ee697a    vmov.f32 s14, s19
0x100e444c  77eea77a    vadd.f32 s15, s15, s15
0x100e4450  a6eeeb7a    vfms.f32 s14, s13, s23
0x100e4454  b7eec76a    vcvt.f64.f32 d6, s14
0x100e4458  b7eee77a    vcvt.f64.f32 d7, s15
0x100e445c  53ec162b    vmov     r2, r3, d6
0x100e4460  51ec170b    vmov     r0, r1, d7
0x100e4464  dbf762fb    bl       #0x100bfb2c
0x100e4468  41ec170b    vmov     d7, r0, r1
0x100e446c  b7eec77b    vcvt.f32.f64 s14, d7
0x100e4470  68eec87a    vnmul.f32 s15, s17, s16
0x100e4474  dfed1daa    vldr     s21, [pc, #0x74]
0x100e4478  ebee097a    vfma.f32 s15, s22, s18
0x100e447c  27ee2a7a    vmul.f32 s14, s14, s21
0x100e4480  77eea77a    vadd.f32 s15, s15, s15
0x100e4484  0f9b        ldr      r3, [sp, #0x3c]
0x100e4486  83ed007a    vstr     s14, [r3]
0x100e448a  b7eee77a    vcvt.f64.f32 d7, s15
0x100e448e  51ec170b    vmov     r0, r1, d7
0x100e4492  dbf723fb    bl       #0x100bfadc
0x100e4496  41ec170b    vmov     d7, r0, r1
0x100e449a  28ee098a    vmul.f32 s16, s16, s18
0x100e449e  b7eec77b    vcvt.f32.f64 s14, d7
