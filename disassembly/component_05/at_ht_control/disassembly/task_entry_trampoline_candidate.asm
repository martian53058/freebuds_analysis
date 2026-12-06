0x10094a44  101f        subs     r0, r2, #4
0x10094a46  0020        movs     r0, #0
0x10094a48  10b5        push     {r4, lr}
0x10094a4a  1149        ldr      r1, [pc, #0x44]
0x10094a4c  1148        ldr      r0, [pc, #0x44]
0x10094a4e  0ef08df8    bl       #0x100a2b6c
0x10094a52  14f0b3f8    bl       #0x100a8bbc
0x10094a56  0ff0f5fa    bl       #0x100a4044
0x10094a5a  0ff033fb    bl       #0x100a40c4
0x10094a5e  1df083f9    bl       #0x100b1d68
0x10094a62  06f015fb    bl       #0x1009b090
0x10094a66  06f027fb    bl       #0x1009b0b8
0x10094a6a  0b48        ldr      r0, [pc, #0x2c]
0x10094a6c  52f034fb    bl       #0x100e70d8
0x10094a70  0024        movs     r4, #0
0x10094a72  41f28830    movw     r0, #0x1388
0x10094a76  20f0d9fc    bl       #0x100b542c
0x10094a7a  19f07dfa    bl       #0x100adf78
0x10094a7e  022c        cmp      r4, #2
0x10094a80  02d9        bls      #0x10094a88
0x10094a82  19f01bff    bl       #0x100ae8bc
0x10094a86  0024        movs     r4, #0
0x10094a88  0134        adds     r4, #1
0x10094a8a  e4b2        uxtb     r4, r4
0x10094a8c  f1e7        b        #0x10094a72
0x10094a8e  00bf        nop      
0x10094a90  3000        movs     r0, r6
0x10094a92  0040        ands     r0, r0
0x10094a94  ca68        ldr      r2, [r1, #0xc]
0x10094a96  00ff2a1f    vpmax.f32 d1, d0, d26
0x10094a9a  0020        movs     r0, #0
0x10094a9c  10b5        push     {r4, lr}
0x10094a9e  104c        ldr      r4, [pc, #0x40]
0x10094aa0  e36a        ldr      r3, [r4, #0x2c]
0x10094aa2  03b1        cbz      r3, #0x10094aa6
0x10094aa4  9847        blx      r3
0x10094aa6  e36d        ldr      r3, [r4, #0x5c]
0x10094aa8  03b1        cbz      r3, #0x10094aac
0x10094aaa  9847        blx      r3
0x10094aac  0021        movs     r1, #0
0x10094aae  0c4a        ldr      r2, [pc, #0x30]
0x10094ab0  606a        ldr      r0, [r4, #0x24]
0x10094ab2  20f067fb    bl       #0x100b5184
0x10094ab6  0146        mov      r1, r0
0x10094ab8  a062        str      r0, [r4, #0x28]
0x10094aba  10b9        cbnz     r0, #0x10094ac2
0x10094abc  1920        movs     r0, #0x19
0x10094abe  0cf039fd    bl       #0x100a1534
0x10094ac2  0021        movs     r1, #0
0x10094ac4  074a        ldr      r2, [pc, #0x1c]
0x10094ac6  606d        ldr      r0, [r4, #0x54]
0x10094ac8  20f05cfb    bl       #0x100b5184
0x10094acc  a065        str      r0, [r4, #0x58]
0x10094ace  28b9        cbnz     r0, #0x10094adc
0x10094ad0  bde81040    pop.w    {r4, lr}
0x10094ad4  0121        movs     r1, #1
0x10094ad6  1920        movs     r0, #0x19
0x10094ad8  0cf02cbd    b.w      #0x100a1534
0x10094adc  10bd        pop      {r4, pc}
0x10094ade  00bf        nop      
0x10094ae0  0010        asrs     r0, r0, #0x20
0x10094ae2  0020        movs     r0, #0
0x10094ae4  3010        asrs     r0, r6, #0x20
0x10094ae6  0020        movs     r0, #0
0x10094ae8  0a46        mov      r2, r1
0x10094aea  30b4        push     {r4, r5}
0x10094aec  c8b1        cbz      r0, #0x10094b22
0x10094aee  c1b1        cbz      r1, #0x10094b22
0x10094af0  8468        ldr      r4, [r0, #8]
0x10094af2  c368        ldr      r3, [r0, #0xc]
0x10094af4  0168        ldr      r1, [r0]
0x10094af6  1d1b        subs     r5, r3, r4
0x10094af8  8d42        cmp      r5, r1
0x10094afa  09d2        bhs      #0x10094b10
0x10094afc  0133        adds     r3, #1
0x10094afe  c360        str      r3, [r0, #0xc]
0x10094b00  c468        ldr      r4, [r0, #0xc]
0x10094b02  4368        ldr      r3, [r0, #4]
0x10094b04  0069        ldr      r0, [r0, #0x10]
0x10094b06  04fb0300    mla      r0, r4, r3, r0
0x10094b0a  30bc        pop      {r4, r5}
0x10094b0c  29f0a3bf    b.w      #0x100bea56
0x10094b10  a142        cmp      r1, r4
0x10094b12  94bf        ite      ls
0x10094b14  0024        movls    r4, #0
0x10094b16  0134        addhi    r4, #1
0x10094b18  9942        cmp      r1, r3
0x10094b1a  8460        str      r4, [r0, #8]
0x10094b1c  eed8        bhi      #0x10094afc
0x10094b1e  0023        movs     r3, #0
0x10094b20  ede7        b        #0x10094afe
0x10094b22  30bc        pop      {r4, r5}
0x10094b24  7047        bx       lr
0x10094b26  0020        movs     r0, #0
0x10094b28  04f02cbc    b.w      #0x10099384
0x10094b2c  38b5        push     {r3, r4, r5, lr}
0x10094b2e  0623        movs     r3, #6
0x10094b30  0d46        mov      r5, r1
0x10094b32  1446        mov      r4, r2
0x10094b34  0948        ldr      r0, [pc, #0x24]
0x10094b36  0a46        mov      r2, r1
0x10094b38  1946        mov      r1, r3
0x10094b3a  29f08cff    bl       #0x100bea56
0x10094b3e  28b1        cbz      r0, #0x10094b4c
0x10094b40  40f22d12    movw     r2, #0x12d
