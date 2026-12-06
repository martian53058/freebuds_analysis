0x100deb30  1b68        ldr      r3, [r3]
0x100deb32  0393        str      r3, [sp, #0xc]
0x100deb34  4ff00003    mov.w    r3, #0
0x100deb38  0023        movs     r3, #0
0x100deb3a  0128        cmp      r0, #1
0x100deb3c  cde90033    strd     r3, r3, [sp]
0x100deb40  0293        str      r3, [sp, #8]
0x100deb42  13d8        bhi      #0x100deb6c
0x100deb44  104b        ldr      r3, [pc, #0x40]
0x100deb46  4d68        ldr      r5, [r1, #4]
0x100deb48  8c68        ldr      r4, [r1, #8]
0x100deb4a  1b68        ldr      r3, [r3]
0x100deb4c  0968        ldr      r1, [r1]
0x100deb4e  012b        cmp      r3, #1
0x100deb50  c1f10001    rsb.w    r1, r1, #0
0x100deb54  0cbf        ite      eq
0x100deb56  6d42        rsbeq    r5, r5, #0
0x100deb58  6442        rsbne    r4, r4, #0
0x100deb5a  0291        str      r1, [sp, #8]
0x100deb5c  0146        mov      r1, r0
0x100deb5e  6846        mov      r0, sp
0x100deb60  0cbf        ite      eq
0x100deb62  0095        streq    r5, [sp]
0x100deb64  0095        strne    r5, [sp]
0x100deb66  0194        str      r4, [sp, #4]
0x100deb68  04f0f2fe    bl       #0x100e3950
0x100deb6c  054b        ldr      r3, [pc, #0x14]
0x100deb6e  1a68        ldr      r2, [r3]
0x100deb70  039b        ldr      r3, [sp, #0xc]
0x100deb72  5a40        eors     r2, r3
0x100deb74  4ff00003    mov.w    r3, #0
0x100deb78  01d0        beq      #0x100deb7e
0x100deb7a  e0f7b5fd    bl       #0x100bf6e8
0x100deb7e  05b0        add      sp, #0x14
0x100deb80  30bd        pop      {r4, r5, pc}
0x100deb82  00bf        nop      
0x100deb84  0c1f        subs     r4, r1, #4
0x100deb86  0020        movs     r0, #0
0x100deb88  543e        subs     r6, #0x54
0x100deb8a  2a00        movs     r2, r5
0x100deb8c  f8b5        push     {r3, r4, r5, r6, r7, lr}
0x100deb8e  0446        mov      r4, r0
0x100deb90  38b9        cbnz     r0, #0x100deba2
0x100deb92  0346        mov      r3, r0
0x100deb94  0246        mov      r2, r0
0x100deb96  6b49        ldr      r1, [pc, #0x1ac]
0x100deb98  6b48        ldr      r0, [pc, #0x1ac]
0x100deb9a  baf7abfc    bl       #0x100994f4
0x100deb9e  0020        movs     r0, #0
0x100deba0  69e0        b        #0x100dec76
0x100deba2  94f82f26    ldrb.w   r2, [r4, #0x62f]
0x100deba6  90f83006    ldrb.w   r0, [r0, #0x630]
0x100debaa  561e        subs     r6, r2, #1
0x100debac  0128        cmp      r0, #1
0x100debae  f6b2        uxtb     r6, r6
