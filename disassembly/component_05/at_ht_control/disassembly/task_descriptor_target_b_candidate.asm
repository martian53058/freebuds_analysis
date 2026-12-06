0x100a18a4  00f012bb    b.w      #0x100a1ecc
0x100a18a8  73b5        push     {r0, r1, r4, r5, r6, lr}
0x100a18aa  0d46        mov      r5, r1
0x100a18ac  0446        mov      r4, r0
0x100a18ae  1146        mov      r1, r2
0x100a18b0  1a46        mov      r2, r3
0x100a18b2  dde90636    ldrd     r3, r6, [sp, #0x18]
0x100a18b6  c0b1        cbz      r0, #0x100a18ea
0x100a18b8  b5f5004f    cmp.w    r5, #0x8000
0x100a18bc  15d8        bhi      #0x100a18ea
0x100a18be  a6b1        cbz      r6, #0x100a18ea
0x100a18c0  99b1        cbz      r1, #0x100a18ea
0x100a18c2  92b1        cbz      r2, #0x100a18ea
0x100a18c4  8bb1        cbz      r3, #0x100a18ea
0x100a18c6  0078        ldrb     r0, [r0]
0x100a18c8  c0f30210    ubfx     r0, r0, #4, #3
0x100a18cc  0328        cmp      r0, #3
0x100a18ce  0ad1        bne      #0x100a18e6
0x100a18d0  0091        str      r1, [sp]
0x100a18d2  a8b2        uxth     r0, r5
0x100a18d4  2146        mov      r1, r4
0x100a18d6  00f05ffe    bl       #0x100a2598
0x100a18da  0146        mov      r1, r0
0x100a18dc  2046        mov      r0, r4
0x100a18de  b047        blx      r6
0x100a18e0  0020        movs     r0, #0
0x100a18e2  02b0        add      sp, #8
0x100a18e4  70bd        pop      {r4, r5, r6, pc}
0x100a18e6  0021        movs     r1, #0
0x100a18e8  f8e7        b        #0x100a18dc
0x100a18ea  0120        movs     r0, #1
0x100a18ec  f9e7        b        #0x100a18e2
0x100a18ee  70b5        push     {r4, r5, r6, lr}
0x100a18f0  0e46        mov      r6, r1
0x100a18f2  1546        mov      r5, r2
0x100a18f4  0446        mov      r4, r0
0x100a18f6  d8b1        cbz      r0, #0x100a1930
0x100a18f8  b1f5004f    cmp.w    r1, #0x8000
0x100a18fc  18d8        bhi      #0x100a1930
0x100a18fe  bab1        cbz      r2, #0x100a1930
0x100a1900  0378        ldrb     r3, [r0]
0x100a1902  1b09        lsrs     r3, r3, #4
0x100a1904  0a2b        cmp      r3, #0xa
0x100a1906  09d0        beq      #0x100a191c
0x100a1908  03f00703    and      r3, r3, #7
0x100a190c  032b        cmp      r3, #3
0x100a190e  0ad0        beq      #0x100a1926
0x100a1910  0020        movs     r0, #0
0x100a1912  0146        mov      r1, r0
0x100a1914  2046        mov      r0, r4
0x100a1916  a847        blx      r5
0x100a1918  0020        movs     r0, #0
0x100a191a  70bd        pop      {r4, r5, r6, pc}
0x100a191c  0146        mov      r1, r0
0x100a191e  b0b2        uxth     r0, r6
0x100a1920  00f0d0fd    bl       #0x100a24c4
0x100a1924  f5e7        b        #0x100a1912
0x100a1926  0146        mov      r1, r0
0x100a1928  b0b2        uxth     r0, r6
0x100a192a  00f0fffd    bl       #0x100a252c
0x100a192e  f0e7        b        #0x100a1912
0x100a1930  0120        movs     r0, #1
0x100a1932  f2e7        b        #0x100a191a
0x100a1934  f0b5        push     {r4, r5, r6, r7, lr}
0x100a1936  224b        ldr      r3, [pc, #0x88]
0x100a1938  8db0        sub      sp, #0x34
0x100a193a  1b68        ldr      r3, [r3]
0x100a193c  0b93        str      r3, [sp, #0x2c]
0x100a193e  4ff00003    mov.w    r3, #0
0x100a1942  0324        movs     r4, #3
0x100a1944  1f4f        ldr      r7, [pc, #0x7c]
0x100a1946  204e        ldr      r6, [pc, #0x80]
0x100a1948  204d        ldr      r5, [pc, #0x80]
0x100a194a  0121        movs     r1, #1
0x100a194c  0022        movs     r2, #0
0x100a194e  0846        mov      r0, r1
0x100a1950  13f068ff    bl       #0x100b5824
0x100a1954  0121        movs     r1, #1
0x100a1956  0022        movs     r2, #0
0x100a1958  47f8040b    str      r0, [r7], #4
0x100a195c  0846        mov      r0, r1
0x100a195e  13f061ff    bl       #0x100b5824
0x100a1962  0121        movs     r1, #1
0x100a1964  46f8040b    str      r0, [r6], #4
0x100a1968  0022        movs     r2, #0
0x100a196a  0846        mov      r0, r1
0x100a196c  13f05aff    bl       #0x100b5824
0x100a1970  013c        subs     r4, #1
0x100a1972  45f8040b    str      r0, [r5], #4
0x100a1976  e8d1        bne      #0x100a194a
0x100a1978  154b        ldr      r3, [pc, #0x54]
0x100a197a  6846        mov      r0, sp
0x100a197c  0093        str      r3, [sp]
0x100a197e  154b        ldr      r3, [pc, #0x54]
0x100a1980  0193        str      r3, [sp, #4]
0x100a1982  154b        ldr      r3, [pc, #0x54]
0x100a1984  0293        str      r3, [sp, #8]
0x100a1986  154b        ldr      r3, [pc, #0x54]
0x100a1988  0393        str      r3, [sp, #0xc]
0x100a198a  154b        ldr      r3, [pc, #0x54]
0x100a198c  0593        str      r3, [sp, #0x14]
0x100a198e  154b        ldr      r3, [pc, #0x54]
0x100a1990  0493        str      r3, [sp, #0x10]
0x100a1992  154b        ldr      r3, [pc, #0x54]
0x100a1994  0793        str      r3, [sp, #0x1c]
0x100a1996  154b        ldr      r3, [pc, #0x54]
0x100a1998  0693        str      r3, [sp, #0x18]
0x100a199a  154b        ldr      r3, [pc, #0x54]
0x100a199c  0993        str      r3, [sp, #0x24]
0x100a199e  154b        ldr      r3, [pc, #0x54]
0x100a19a0  0893        str      r3, [sp, #0x20]
0x100a19a2  154b        ldr      r3, [pc, #0x54]
