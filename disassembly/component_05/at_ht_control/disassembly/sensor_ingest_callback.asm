0x100e3950  2de9f041    push.w   {r4, r5, r6, r7, r8, lr}
0x100e3954  6d4b        ldr      r3, [pc, #0x1b4]
0x100e3956  8ab0        sub      sp, #0x28
0x100e3958  1b68        ldr      r3, [r3]
0x100e395a  0993        str      r3, [sp, #0x24]
0x100e395c  4ff00003    mov.w    r3, #0
0x100e3960  0028        cmp      r0, #0
0x100e3962  00f0c980    beq.w    #0x100e3af8
0x100e3966  6a4b        ldr      r3, [pc, #0x1a8]
0x100e3968  1c69        ldr      r4, [r3, #0x10]
0x100e396a  9442        cmp      r4, r2
0x100e396c  694c        ldr      r4, [pc, #0x1a4]
0x100e396e  0bdd        ble      #0x100e3988
0x100e3970  5b69        ldr      r3, [r3, #0x14]
0x100e3972  9342        cmp      r3, r2
0x100e3974  08da        bge      #0x100e3988
0x100e3976  2368        ldr      r3, [r4]
0x100e3978  132b        cmp      r3, #0x13
0x100e397a  05d8        bhi      #0x100e3988
0x100e397c  664e        ldr      r6, [pc, #0x198]
0x100e397e  0133        adds     r3, #1
0x100e3980  3568        ldr      r5, [r6]
0x100e3982  2360        str      r3, [r4]
0x100e3984  2a44        add      r2, r5
0x100e3986  3260        str      r2, [r6]
0x100e3988  2368        ldr      r3, [r4]
0x100e398a  142b        cmp      r3, #0x14
0x100e398c  13d1        bne      #0x100e39b6
0x100e398e  624b        ldr      r3, [pc, #0x188]
0x100e3990  b3ee047a    vmov.f32 s14, #2.000000e+01
0x100e3994  d3ed007a    vldr     s15, [r3]
0x100e3998  f8ee677a    vcvt.f32.u32 s15, s15
0x100e399c  c7ee876a    vdiv.f32 s13, s15, s14
0x100e39a0  9fed5e7a    vldr     s14, [pc, #0x178]
0x100e39a4  c6ee877a    vdiv.f32 s15, s13, s14
0x100e39a8  b6ee007a    vmov.f32 s14, #5.000000e-01
0x100e39ac  67ee877a    vmul.f32 s15, s15, s14
0x100e39b0  5b4b        ldr      r3, [pc, #0x16c]
0x100e39b2  c3ed007a    vstr     s15, [r3]
0x100e39b6  01bb        cbnz     r1, #0x100e39fa
0x100e39b8  d0ed007a    vldr     s15, [r0]
0x100e39bc  f8eee77a    vcvt.f32.s32 s15, s15
0x100e39c0  584a        ldr      r2, [pc, #0x160]
0x100e39c2  1368        ldr      r3, [r2]
0x100e39c4  0133        adds     r3, #1
0x100e39c6  1360        str      r3, [r2]
0x100e39c8  574b        ldr      r3, [pc, #0x15c]
0x100e39ca  c3ed007a    vstr     s15, [r3]
0x100e39ce  d0ed017a    vldr     s15, [r0, #4]
0x100e39d2  f8eee77a    vcvt.f32.s32 s15, s15
0x100e39d6  c3ed017a    vstr     s15, [r3, #4]
0x100e39da  d0ed027a    vldr     s15, [r0, #8]
0x100e39de  f8eee77a    vcvt.f32.s32 s15, s15
0x100e39e2  c3ed027a    vstr     s15, [r3, #8]
0x100e39e6  494b        ldr      r3, [pc, #0x124]
0x100e39e8  1a68        ldr      r2, [r3]
0x100e39ea  099b        ldr      r3, [sp, #0x24]
0x100e39ec  5a40        eors     r2, r3
0x100e39ee  4ff00003    mov.w    r3, #0
0x100e39f2  00f08780    beq.w    #0x100e3b04
0x100e39f6  dbf777fe    bl       #0x100bf6e8
0x100e39fa  0129        cmp      r1, #1
0x100e39fc  7fd1        bne      #0x100e3afe
0x100e39fe  494b        ldr      r3, [pc, #0x124]
0x100e3a00  1b68        ldr      r3, [r3]
0x100e3a02  002b        cmp      r3, #0
0x100e3a04  7bd0        beq      #0x100e3afe
0x100e3a06  494f        ldr      r7, [pc, #0x124]
0x100e3a08  dff83cc1    ldr.w    ip, [pc, #0x13c]
0x100e3a0c  3b68        ldr      r3, [r7]
0x100e3a0e  43b3        cbz      r3, #0x100e3a62
0x100e3a10  0a22        movs     r2, #0xa
0x100e3a12  93fbf2f4    sdiv     r4, r3, r2
0x100e3a16  02fb1433    mls      r3, r2, r4, r3
0x100e3a1a  13bb        cbnz     r3, #0x100e3a62
0x100e3a1c  1d46        mov      r5, r3
0x100e3a1e  9846        mov      r8, r3
0x100e3a20  dcf80020    ldr.w    r2, [ip]
0x100e3a24  dff80ce1    ldr.w    lr, [pc, #0x10c]
0x100e3a28  414e        ldr      r6, [pc, #0x104]
0x100e3a2a  50f82340    ldr.w    r4, [r0, r3, lsl #2]
0x100e3a2e  beec017a    vldmia   lr!, {s14}
0x100e3a32  07ee904a    vmov     s15, r4
0x100e3a36  f8eee77a    vcvt.f32.s32 s15, s15
0x100e3a3a  f4ee477a    vcmp.f32 s15, s14
0x100e3a3e  f1ee10fa    vmrs     apsr_nzcv, fpscr
0x100e3a42  4dd1        bne      #0x100e3ae0
0x100e3a44  3468        ldr      r4, [r6]
0x100e3a46  0134        adds     r4, #1
0x100e3a48  632c        cmp      r4, #0x63
0x100e3a4a  3460        str      r4, [r6]
0x100e3a4c  50dc        bgt      #0x100e3af0
0x100e3a4e  0133        adds     r3, #1
0x100e3a50  032b        cmp      r3, #3
0x100e3a52  06f10406    add.w    r6, r6, #4
0x100e3a56  e8d1        bne      #0x100e3a2a
0x100e3a58  0db1        cbz      r5, #0x100e3a5e
0x100e3a5a  ccf80020    str.w    r2, [ip]
0x100e3a5e  0023        movs     r3, #0
0x100e3a60  3b60        str      r3, [r7]
0x100e3a62  3b68        ldr      r3, [r7]
0x100e3a64  dcf80050    ldr.w    r5, [ip]
0x100e3a68  0133        adds     r3, #1
0x100e3a6a  3b60        str      r3, [r7]
0x100e3a6c  002d        cmp      r5, #0
0x100e3a6e  35d1        bne      #0x100e3adc
0x100e3a70  d0ed007a    vldr     s15, [r0]
0x100e3a74  f8eee77a    vcvt.f32.s32 s15, s15
0x100e3a78  2e49        ldr      r1, [pc, #0xb8]
0x100e3a7a  2f4a        ldr      r2, [pc, #0xbc]
0x100e3a7c  c1ed007a    vstr     s15, [r1]
0x100e3a80  d0ed017a    vldr     s15, [r0, #4]
0x100e3a84  f8eee77a    vcvt.f32.s32 s15, s15
0x100e3a88  c1ed017a    vstr     s15, [r1, #4]
0x100e3a8c  d0ed027a    vldr     s15, [r0, #8]
0x100e3a90  f8eee77a    vcvt.f32.s32 s15, s15
0x100e3a94  1368        ldr      r3, [r2]
0x100e3a96  c1ed027a    vstr     s15, [r1, #8]
0x100e3a9a  0133        adds     r3, #1
0x100e3a9c  1360        str      r3, [r2]
0x100e3a9e  204a        ldr      r2, [pc, #0x80]
0x100e3aa0  264b        ldr      r3, [pc, #0x98]
0x100e3aa2  1268        ldr      r2, [r2]
0x100e3aa4  01ae        add      r6, sp, #4
0x100e3aa6  2048        ldr      r0, [pc, #0x80]
0x100e3aa8  00f034fa    bl       #0x100e3f14
0x100e3aac  05ac        add      r4, sp, #0x14
0x100e3aae  3046        mov      r0, r6
0x100e3ab0  00f054fc    bl       #0x100e435c
0x100e3ab4  96e80f00    ldm.w    r6, {r0, r1, r2, r3}
0x100e3ab8  84e80f00    stm.w    r4, {r0, r1, r2, r3}
0x100e3abc  204e        ldr      r6, [pc, #0x80]
0x100e3abe  0135        adds     r5, #1
0x100e3ac0  06f11007    add.w    r7, r6, #0x10
0x100e3ac4  0f2d        cmp      r5, #0xf
0x100e3ac6  97e80f00    ldm.w    r7, {r0, r1, r2, r3}
0x100e3aca  86e80f00    stm.w    r6, {r0, r1, r2, r3}
0x100e3ace  3e46        mov      r6, r7
