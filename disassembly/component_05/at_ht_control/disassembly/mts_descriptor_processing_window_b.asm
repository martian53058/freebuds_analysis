0x101877d0  f74f        ldr      r7, [pc, #0x3dc]
0x101877d2  0746        mov      r7, r0
0x101877d4  01d0        beq      #0x101877da
0x101877d6  042b        cmp      r3, #4
0x101877d8  06d1        bne      #0x101877e8
0x101877da  0022        movs     r2, #0
0x101877dc  2449        ldr      r1, [pc, #0x90]
0x101877de  2548        ldr      r0, [pc, #0x94]
0x101877e0  47f00607    orr      r7, r7, #6
0x101877e4  46f048ff    bl       #0x101ce678
0x101877e8  3023        movs     r3, #0x30
0x101877ea  234d        ldr      r5, [pc, #0x8c]
0x101877ec  0026        movs     r6, #0
0x101877ee  6b70        strb     r3, [r5, #1]
0x101877f0  2b23        movs     r3, #0x2b
0x101877f2  4ff0ff38    mov.w    r8, #-1
0x101877f6  214c        ldr      r4, [pc, #0x84]
0x101877f8  dff88490    ldr.w    sb, [pc, #0x84]
0x101877fc  dff88cb0    ldr.w    fp, [pc, #0x8c]
0x10187800  dff88ca0    ldr.w    sl, [pc, #0x8c]
0x10187804  2b70        strb     r3, [r5]
0x10187806  ae70        strb     r6, [r5, #2]
0x10187808  ee70        strb     r6, [r5, #3]
0x1018780a  a389        ldrh     r3, [r4, #0xc]
0x1018780c  1f42        tst      r7, r3
0x1018780e  0bd0        beq      #0x10187828
0x10187810  2078        ldrb     r0, [r4]
0x10187812  1428        cmp      r0, #0x14
0x10187814  19d0        beq      #0x1018784a
0x10187816  47f003f8    bl       #0x101ce820
0x1018781a  0246        mov      r2, r0
0x1018781c  a8b9        cbnz     r0, #0x1018784a
0x1018781e  5946        mov      r1, fp
0x10187820  5046        mov      r0, sl
0x10187822  2378        ldrb     r3, [r4]
0x10187824  46f028ff    bl       #0x101ce678
0x10187828  0136        adds     r6, #1
0x1018782a  042e        cmp      r6, #4
0x1018782c  04f11804    add.w    r4, r4, #0x18
0x10187830  ebd1        bne      #0x1018780a
0x10187832  134b        ldr      r3, [pc, #0x4c]
0x10187834  cdf80080    str.w    r8, [sp]
0x10187838  0022        movs     r2, #0
0x1018783a  1b78        ldrb     r3, [r3]
0x1018783c  1149        ldr      r1, [pc, #0x44]
0x1018783e  1248        ldr      r0, [pc, #0x48]
0x10187840  46f01aff    bl       #0x101ce678
0x10187844  03b0        add      sp, #0xc
0x10187846  bde8f08f    pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0x1018784a  ea78        ldrb     r2, [r5, #3]
0x1018784c  ab78        ldrb     r3, [r5, #2]
0x1018784e  43ea0223    orr.w    r3, r3, r2, lsl #8
0x10187852  a289        ldrh     r2, [r4, #0xc]
0x10187854  1343        orrs     r3, r2
0x10187856  ab70        strb     r3, [r5, #2]
0x10187858  1b0a        lsrs     r3, r3, #8
0x1018785a  eb70        strb     r3, [r5, #3]
0x1018785c  6368        ldr      r3, [r4, #4]
0x1018785e  002b        cmp      r3, #0
0x10187860  e2d0        beq      #0x10187828
0x10187862  4345        cmp      r3, r8
0x10187864  3ebf        ittt     lo
0x10187866  2278        ldrblo   r2, [r4]
0x10187868  9846        movlo    r8, r3
0x1018786a  89f80020    strblo.w r2, [sb]
0x1018786e  dbe7        b        #0x10187828
0x10187870  30f40100    bics     r0, r0, #0x810000
0x10187874  e950        str      r1, [r5, r3]
