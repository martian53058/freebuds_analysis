0x10187b00  0003        lsls     r0, r0, #0xc
0x10187b02  b3f7fffd    bl       #0x1013b704
0x10187b06  734c        ldr      r4, [pc, #0x1cc]
0x10187b08  0246        mov      r2, r0
0x10187b0a  0028        cmp      r0, #0
0x10187b0c  54d1        bne      #0x10187bb8
0x10187b0e  7249        ldr      r1, [pc, #0x1c8]
0x10187b10  7248        ldr      r0, [pc, #0x1c8]
0x10187b12  46f0b1fd    bl       #0x101ce678
0x10187b16  0123        movs     r3, #1
0x10187b18  0022        movs     r2, #0
0x10187b1a  2380        strh     r3, [r4]
0x10187b1c  7048        ldr      r0, [pc, #0x1c0]
0x10187b1e  714b        ldr      r3, [pc, #0x1c4]
0x10187b20  1978        ldrb     r1, [r3]
0x10187b22  0632        adds     r2, #6
0x10187b24  1329        cmp      r1, #0x13
0x10187b26  98bf        it       ls
0x10187b28  9c68        ldrls    r4, [r3, #8]
0x10187b2a  03f11803    add.w    r3, r3, #0x18
0x10187b2e  98bf        it       ls
0x10187b30  40f82140    strls.w  r4, [r0, r1, lsl #2]
0x10187b34  122a        cmp      r2, #0x12
0x10187b36  f3d1        bne      #0x10187b20
0x10187b38  0022        movs     r2, #0
0x10187b3a  6b4b        ldr      r3, [pc, #0x1ac]
0x10187b3c  6b48        ldr      r0, [pc, #0x1ac]
0x10187b3e  1978        ldrb     r1, [r3]
0x10187b40  0632        adds     r2, #6
0x10187b42  1329        cmp      r1, #0x13
0x10187b44  98bf        it       ls
0x10187b46  9c68        ldrls    r4, [r3, #8]
0x10187b48  03f11803    add.w    r3, r3, #0x18
0x10187b4c  98bf        it       ls
0x10187b4e  40f82140    strls.w  r4, [r0, r1, lsl #2]
0x10187b52  182a        cmp      r2, #0x18
0x10187b54  f3d1        bne      #0x10187b3e
0x10187b56  0026        movs     r6, #0
0x10187b58  0420        movs     r0, #4
0x10187b5a  8df81360    strb.w   r6, [sp, #0x13]
0x10187b5e  8df81460    strb.w   r6, [sp, #0x14]
0x10187b62  46f09dfc    bl       #0x101ce4a0
0x10187b66  0446        mov      r4, r0
0x10187b68  68bb        cbnz     r0, #0x10187bc6
0x10187b6a  0246        mov      r2, r0
0x10187b6c  5a49        ldr      r1, [pc, #0x168]
0x10187b6e  6048        ldr      r0, [pc, #0x180]
0x10187b70  46f082fd    bl       #0x101ce678
0x10187b74  0022        movs     r2, #0
0x10187b76  2b7f        ldrb     r3, [r5, #0x1c]
0x10187b78  5e49        ldr      r1, [pc, #0x178]
0x10187b7a  5f48        ldr      r0, [pc, #0x17c]
0x10187b7c  46f07cfd    bl       #0x101ce678
0x10187b80  0f20        movs     r0, #0xf
0x10187b82  46f0d1fb    bl       #0x101ce328
0x10187b86  0246        mov      r2, r0
0x10187b88  0028        cmp      r0, #0
0x10187b8a  6ad0        beq      #0x10187c62
0x10187b8c  5249        ldr      r1, [pc, #0x148]
0x10187b8e  5b48        ldr      r0, [pc, #0x16c]
0x10187b90  0022        movs     r2, #0
0x10187b92  46f071fd    bl       #0x101ce678
0x10187b96  40f2ad61    movw     r1, #0x6ad
0x10187b9a  0920        movs     r0, #9
0x10187b9c  46f084fe    bl       #0x101ce8a8
0x10187ba0  4ff0ff34    mov.w    r4, #-1
0x10187ba4  494b        ldr      r3, [pc, #0x124]
0x10187ba6  1a68        ldr      r2, [r3]
0x10187ba8  099b        ldr      r3, [sp, #0x24]
0x10187baa  5a40        eors     r2, r3
0x10187bac  4ff00003    mov.w    r3, #0
0x10187bb0  00f08980    beq.w    #0x10187cc6
0x10187bb4  47f038f8    bl       #0x101cec28
0x10187bb8  90f90030    ldrsb.w  r3, [r0]
0x10187bbc  312b        cmp      r3, #0x31
0x10187bbe  0cbf        ite      eq
0x10187bc0  0123        moveq    r3, #1
0x10187bc2  0223        movne    r3, #2
0x10187bc4  a8e7        b        #0x10187b18
0x10187bc6  0423        movs     r3, #4
0x10187bc8  3246        mov      r2, r6
0x10187bca  1946        mov      r1, r3
0x10187bcc  46f0fcfc    bl       #0x101ce5c8
0x10187bd0  0422        movs     r2, #4
0x10187bd2  2046        mov      r0, r4
0x10187bd4  444b        ldr      r3, [pc, #0x110]
0x10187bd6  0df11301    add.w    r1, sp, #0x13
0x10187bda  fff76dff    bl       #0x10187ab8
0x10187bde  9df81320    ldrb.w   r2, [sp, #0x13]
0x10187be2  b2b1        cbz      r2, #0x10187c12
0x10187be4  2146        mov      r1, r4
0x10187be6  2846        mov      r0, r5
0x10187be8  46f026fb    bl       #0x101ce238
0x10187bec  0130        adds     r0, #1
0x10187bee  04d1        bne      #0x10187bfa
0x10187bf0  3246        mov      r2, r6
0x10187bf2  3949        ldr      r1, [pc, #0xe4]
0x10187bf4  4248        ldr      r0, [pc, #0x108]
0x10187bf6  46f03ffd    bl       #0x101ce678
0x10187bfa  2046        mov      r0, r4
0x10187bfc  46f0acfe    bl       #0x101ce958
0x10187c00  0320        movs     r0, #3
0x10187c02  46f04dfc    bl       #0x101ce4a0
0x10187c06  0446        mov      r4, r0
0x10187c08  30b9        cbnz     r0, #0x10187c18
0x10187c0a  0246        mov      r2, r0
0x10187c0c  3249        ldr      r1, [pc, #0xc8]
0x10187c0e  3d48        ldr      r0, [pc, #0xf4]
0x10187c10  aee7        b        #0x10187b70
0x10187c12  3149        ldr      r1, [pc, #0xc4]
0x10187c14  3c48        ldr      r0, [pc, #0xf0]
0x10187c16  eee7        b        #0x10187bf6
0x10187c18  0323        movs     r3, #3
0x10187c1a  0022        movs     r2, #0
0x10187c1c  1946        mov      r1, r3
0x10187c1e  46f0d3fc    bl       #0x101ce5c8
0x10187c22  0322        movs     r2, #3
0x10187c24  2046        mov      r0, r4
0x10187c26  2f4b        ldr      r3, [pc, #0xbc]
0x10187c28  05a9        add      r1, sp, #0x14
0x10187c2a  fff745ff    bl       #0x10187ab8
0x10187c2e  9df81420    ldrb.w   r2, [sp, #0x14]
0x10187c32  9ab1        cbz      r2, #0x10187c5c
0x10187c34  2146        mov      r1, r4
0x10187c36  2846        mov      r0, r5
0x10187c38  46f0fefa    bl       #0x101ce238
0x10187c3c  0130        adds     r0, #1
0x10187c3e  04d1        bne      #0x10187c4a
0x10187c40  0022        movs     r2, #0
0x10187c42  2549        ldr      r1, [pc, #0x94]
0x10187c44  3148        ldr      r0, [pc, #0xc4]
0x10187c46  46f017fd    bl       #0x101ce678
0x10187c4a  2046        mov      r0, r4
0x10187c4c  46f084fe    bl       #0x101ce958
0x10187c50  0022        movs     r2, #0
0x10187c52  2f49        ldr      r1, [pc, #0xbc]
0x10187c54  2f48        ldr      r0, [pc, #0xbc]
0x10187c56  46f00ffd    bl       #0x101ce678
0x10187c5a  91e7        b        #0x10187b80
0x10187c5c  1e49        ldr      r1, [pc, #0x78]
0x10187c5e  2e48        ldr      r0, [pc, #0xb8]
0x10187c60  f1e7        b        #0x10187c46
0x10187c62  0390        str      r0, [sp, #0xc]
0x10187c64  2d49        ldr      r1, [pc, #0xb4]
0x10187c66  0f20        movs     r0, #0xf
0x10187c68  47f036f8    bl       #0x101cecd8
0x10187c6c  0446        mov      r4, r0
0x10187c6e  40b1        cbz      r0, #0x10187c82
0x10187c70  0f20        movs     r0, #0xf
0x10187c72  47f011f8    bl       #0x101cec98
0x10187c76  039a        ldr      r2, [sp, #0xc]
0x10187c78  1749        ldr      r1, [pc, #0x5c]
0x10187c7a  2948        ldr      r0, [pc, #0xa4]
0x10187c7c  46f0fcfc    bl       #0x101ce678
0x10187c80  8ee7        b        #0x10187ba0
0x10187c82  46f039ff    bl       #0x101ceaf8
0x10187c86  2323        movs     r3, #0x23
0x10187c88  8df81c30    strb.w   r3, [sp, #0x1c]
0x10187c8c  254b        ldr      r3, [pc, #0x94]
0x10187c8e  48f20432    movw     r2, #0x8304
0x10187c92  0893        str      r3, [sp, #0x20]
0x10187c94  1023        movs     r3, #0x10
0x10187c96  0321        movs     r1, #3
0x10187c98  0093        str      r3, [sp]
0x10187c9a  2846        mov      r0, r5
0x10187c9c  05ab        add      r3, sp, #0x14
0x10187c9e  c5f745fa    bl       #0x1014d12c
0x10187ca2  20b1        cbz      r0, #0x10187cae
0x10187ca4  2246        mov      r2, r4
0x10187ca6  0c49        ldr      r1, [pc, #0x30]
0x10187ca8  1f48        ldr      r0, [pc, #0x7c]
0x10187caa  46f0e5fc    bl       #0x101ce678
0x10187cae  cef7a3fd    bl       #0x101567f8
0x10187cb2  1e4b        ldr      r3, [pc, #0x78]
0x10187cb4  4278        ldrb     r2, [r0, #1]
0x10187cb6  1e49        ldr      r1, [pc, #0x78]
0x10187cb8  1a70        strb     r2, [r3]
0x10187cba  1e48        ldr      r0, [pc, #0x78]
0x10187cbc  0022        movs     r2, #0
0x10187cbe  2b7f        ldrb     r3, [r5, #0x1c]
0x10187cc0  46f0dafc    bl       #0x101ce678
0x10187cc4  6ee7        b        #0x10187ba4
0x10187cc6  2046        mov      r0, r4
0x10187cc8  0ab0        add      sp, #0x28
0x10187cca  70bd        pop      {r4, r5, r6, pc}
0x10187ccc  0c1f        subs     r4, r1, #4
0x10187cce  0020        movs     r0, #0
0x10187cd0  e1dd        ble      #0x10187c96
0x10187cd2  0e10        asrs     r6, r1, #0x20
0x10187cd4  7842        rsbs     r0, r7, #0
0x10187cd6  2b00        movs     r3, r5
0x10187cd8  10f40100    ands     r0, r0, #0x810000
0x10187cdc  c453        strh     r4, [r0, r7]
0x10187cde  04ff1042    vqsub.u8 d4, d4, d0
0x10187ce2  2b00        movs     r3, r5
0x10187ce4  681b        subs     r0, r5, r5
0x10187ce6  2a00        movs     r2, r5
0x10187ce8  041b        subs     r4, r0, r4
0x10187cea  2a00        movs     r2, r5
0x10187cec  ac3e        subs     r6, #0xac
0x10187cee  2b00        movs     r3, r5
0x10187cf0  f353        strh     r3, [r6, r7]
0x10187cf2  04ff11f4    vqshl.u8 d15, d1, d4
0x10187cf6  0100        movs     r1, r0
0x10187cf8  a755        strb     r7, [r4, r6]
