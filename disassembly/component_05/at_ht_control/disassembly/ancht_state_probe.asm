0x101c0560  07b5        push     {r0, r1, r2, lr}
0x101c0562  0322        movs     r2, #3
0x101c0564  0190        str      r0, [sp, #4]
0x101c0566  01a9        add      r1, sp, #4
0x101c0568  0348        ldr      r0, [pc, #0xc]
0x101c056a  0df099fe    bl       #0x101ce2a0
0x101c056e  0020        movs     r0, #0
0x101c0570  03b0        add      sp, #0xc
0x101c0572  5df804fb    ldr      pc, [sp], #4
0x101c0576  00bf        nop      
