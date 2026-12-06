0x100958f4  2de9f047    push.w   {r4, r5, r6, r7, r8, sb, sl, lr}
0x100958f8  0022        movs     r2, #0
0x100958fa  1349        ldr      r1, [pc, #0x4c]
0x100958fc  1348        ldr      r0, [pc, #0x4c]
0x100958fe  03f0f9fd    bl       #0x100994f4
0x10095902  0024        movs     r4, #0
0x10095904  4ff0010a    mov.w    sl, #1
0x10095908  41f28838    movw     r8, #0x1388
0x1009590c  42f20f79    movw     sb, #0x270f
0x10095910  0f4f        ldr      r7, [pc, #0x3c]
0x10095912  08fb04f3    mul      r3, r8, r4
0x10095916  4b45        cmp      r3, sb
0x10095918  87f800a0    strb.w   sl, [r7]
0x1009591c  02d9        bls      #0x10095924
0x1009591e  00f055f9    bl       #0x10095bcc
0x10095922  0024        movs     r4, #0
0x10095924  0025        movs     r5, #0
0x10095926  0b4e        ldr      r6, [pc, #0x2c]
0x10095928  56f8043b    ldr      r3, [r6], #4
0x1009592c  03b1        cbz      r3, #0x10095930
0x1009592e  9847        blx      r3
0x10095930  0135        adds     r5, #1
0x10095932  032d        cmp      r5, #3
0x10095934  f8d1        bne      #0x10095928
0x10095936  fff78bff    bl       #0x10095850
0x1009593a  41f28830    movw     r0, #0x1388
0x1009593e  1ff075fd    bl       #0x100b542c
0x10095942  0134        adds     r4, #1
0x10095944  e5e7        b        #0x10095912
0x10095946  00bf        nop      
0x10095948  10f40100    ands     r0, r0, #0x810000
0x1009594c  db3e        subs     r6, #0xdb
