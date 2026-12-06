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
