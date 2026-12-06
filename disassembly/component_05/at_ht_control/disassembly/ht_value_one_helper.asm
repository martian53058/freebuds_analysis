0x101c03c8  37b5        push     {r0, r1, r2, r4, r5, lr}
0x101c03ca  0190        str      r0, [sp, #4]
0x101c03cc  40f20140    movw     r0, #0x401
0x101c03d0  bff792fb    bl       #0x1017faf8
0x101c03d4  0346        mov      r3, r0
0x101c03d6  20b1        cbz      r0, #0x101c03e2
0x101c03d8  0522        movs     r2, #5
0x101c03da  1049        ldr      r1, [pc, #0x40]
0x101c03dc  1048        ldr      r0, [pc, #0x40]
0x101c03de  0ef04bf9    bl       #0x101ce678
0x101c03e2  0198        ldr      r0, [sp, #4]
0x101c03e4  dff7bef9    bl       #0x1019f764
0x101c03e8  0446        mov      r4, r0
0x101c03ea  40b1        cbz      r0, #0x101c03fe
0x101c03ec  0346        mov      r3, r0
0x101c03ee  0522        movs     r2, #5
0x101c03f0  0a49        ldr      r1, [pc, #0x28]
0x101c03f2  0c48        ldr      r0, [pc, #0x30]
0x101c03f4  0ef040f9    bl       #0x101ce678
0x101c03f8  2046        mov      r0, r4
0x101c03fa  03b0        add      sp, #0xc
0x101c03fc  30bd        pop      {r4, r5, pc}
0x101c03fe  dff7d7f9    bl       #0x1019f7b0
0x101c0402  0546        mov      r5, r0
0x101c0404  0028        cmp      r0, #0
0x101c0406  f7d0        beq      #0x101c03f8
0x101c0408  831d        adds     r3, r0, #6
0x101c040a  f5d0        beq      #0x101c03f8
0x101c040c  0346        mov      r3, r0
0x101c040e  0522        movs     r2, #5
0x101c0410  0249        ldr      r1, [pc, #8]
0x101c0412  0548        ldr      r0, [pc, #0x14]
0x101c0414  0ef030f9    bl       #0x101ce678
0x101c0418  2c46        mov      r4, r5
0x101c041a  ede7        b        #0x101c03f8
