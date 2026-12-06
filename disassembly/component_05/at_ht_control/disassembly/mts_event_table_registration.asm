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
