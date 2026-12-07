0x1009ee78  f8b5        push     {r3, r4, r5, r6, r7, lr}
0x1009ee7a  134e        ldr      r6, [pc, #0x4c]
0x1009ee7c  134f        ldr      r7, [pc, #0x4c]
0x1009ee7e  0546        mov      r5, r0
0x1009ee80  4ff0ff31    mov.w    r1, #-1
0x1009ee84  3068        ldr      r0, [r6]
0x1009ee86  16f069fc    bl       #0x100b575c
0x1009ee8a  3b68        ldr      r3, [r7]
0x1009ee8c  1f2b        cmp      r3, #0x1f
0x1009ee8e  0cd9        bls      #0x1009eeaa
0x1009ee90  3068        ldr      r0, [r6]
0x1009ee92  16f087fc    bl       #0x100b57a4
0x1009ee96  0e48        ldr      r0, [pc, #0x38]
0x1009ee98  40f22d12    movw     r2, #0x12d
0x1009ee9c  3b68        ldr      r3, [r7]
0x1009ee9e  0d49        ldr      r1, [pc, #0x34]
0x1009eea0  faf728fb    bl       #0x100994f4
0x1009eea4  4ff0ff30    mov.w    r0, #-1
0x1009eea8  f8bd        pop      {r3, r4, r5, r6, r7, pc}
0x1009eeaa  0c22        movs     r2, #0xc
0x1009eeac  0a4c        ldr      r4, [pc, #0x28]
0x1009eeae  02fb0344    mla      r4, r2, r3, r4
0x1009eeb2  95e80700    ldm.w    r5, {r0, r1, r2}
0x1009eeb6  0133        adds     r3, #1
0x1009eeb8  84e80700    stm.w    r4, {r0, r1, r2}
0x1009eebc  3068        ldr      r0, [r6]
0x1009eebe  3b60        str      r3, [r7]
0x1009eec0  16f070fc    bl       #0x100b57a4
0x1009eec4  0020        movs     r0, #0
0x1009eec6  efe7        b        #0x1009eea8
0x1009eec8  c862        str      r0, [r1, #0x2c]
0x1009eeca  0020        movs     r0, #0
0x1009eecc  c462        str      r4, [r0, #0x2c]
0x1009eece  0020        movs     r0, #0
0x1009eed0  8a03        lsls     r2, r1, #0xe
0x1009eed2  00ff1121    veor     d2, d0, d1
0x1009eed6  0300        movs     r3, r0
0x1009eed8  4461        str      r4, [r0, #0x14]
0x1009eeda  0020        movs     r0, #0
0x1009eedc  aa38        subs     r0, #0xaa
0x1009eede  0228        cmp      r0, #2
0x1009eee0  9cbf        itt      ls
0x1009eee2  024b        ldrls    r3, [pc, #8]
0x1009eee4  43f82010    strls.w  r1, [r3, r0, lsl #2]
0x1009eee8  7047        bx       lr
0x1009eeea  00bf        nop      
0x1009eeec  3861        str      r0, [r7, #0x10]
0x1009eeee  0020        movs     r0, #0
0x1009eef0  2de9f041    push.w   {r4, r5, r6, r7, r8, lr}
0x1009eef4  344b        ldr      r3, [pc, #0xd0]
0x1009eef6  0546        mov      r5, r0
0x1009eef8  1b68        ldr      r3, [r3]
0x1009eefa  3448        ldr      r0, [pc, #0xd0]
0x1009eefc  86b0        sub      sp, #0x18
0x1009eefe  0e46        mov      r6, r1
0x1009ef00  1746        mov      r7, r2
0x1009ef02  3349        ldr      r1, [pc, #0xcc]
0x1009ef04  40f22d12    movw     r2, #0x12d
0x1009ef08  faf7f4fa    bl       #0x100994f4
0x1009ef0c  4ff48063    mov.w    r3, #0x400
0x1009ef10  304c        ldr      r4, [pc, #0xc0]
0x1009ef12  1946        mov      r1, r3
0x1009ef14  0022        movs     r2, #0
0x1009ef16  2046        mov      r0, r4
0x1009ef18  1ff025fe    bl       #0x100beb66
0x1009ef1c  05f15603    add.w    r3, r5, #0x56
0x1009ef20  dbb2        uxtb     r3, r3
0x1009ef22  022b        cmp      r3, #2
0x1009ef24  0cd9        bls      #0x1009ef40
0x1009ef26  2b46        mov      r3, r5
