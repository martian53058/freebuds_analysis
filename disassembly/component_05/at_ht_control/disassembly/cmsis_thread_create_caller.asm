0x100b78e4  88b0        sub      sp, #0x20
0x100b78e6  1b68        ldr      r3, [r3]
0x100b78e8  0793        str      r3, [sp, #0x1c]
0x100b78ea  4ff00003    mov.w    r3, #0
0x100b78ee  1c23        movs     r3, #0x1c
0x100b78f0  0022        movs     r2, #0
0x100b78f2  1946        mov      r1, r3
0x100b78f4  6846        mov      r0, sp
0x100b78f6  07f036f9    bl       #0x100beb66
0x100b78fa  134b        ldr      r3, [pc, #0x4c]
0x100b78fc  134c        ldr      r4, [pc, #0x4c]
0x100b78fe  0093        str      r3, [sp]
0x100b7900  4ff4a063    mov.w    r3, #0x500
0x100b7904  0493        str      r3, [sp, #0x10]
0x100b7906  124b        ldr      r3, [pc, #0x48]
0x100b7908  6946        mov      r1, sp
0x100b790a  0593        str      r3, [sp, #0x14]
0x100b790c  0023        movs     r3, #0
0x100b790e  2046        mov      r0, r4
0x100b7910  adf80430    strh.w   r3, [sp, #4]
0x100b7914  00f0a6fe    bl       #0x100b8664
0x100b7918  40b9        cbnz     r0, #0x100b792c
0x100b791a  0e4b        ldr      r3, [pc, #0x38]
0x100b791c  2268        ldr      r2, [r4]
0x100b791e  1b68        ldr      r3, [r3]
0x100b7920  03ebc213    add.w    r3, r3, r2, lsl #7
0x100b7924  9a88        ldrh     r2, [r3, #4]
0x100b7926  42f48052    orr      r2, r2, #0x1000
0x100b792a  9a80        strh     r2, [r3, #4]
0x100b792c  054b        ldr      r3, [pc, #0x14]
0x100b792e  1a68        ldr      r2, [r3]
0x100b7930  079b        ldr      r3, [sp, #0x1c]
0x100b7932  5a40        eors     r2, r3
0x100b7934  4ff00003    mov.w    r3, #0
0x100b7938  01d0        beq      #0x100b793e
0x100b793a  07f0d5fe    bl       #0x100bf6e8
0x100b793e  08b0        add      sp, #0x20
0x100b7940  10bd        pop      {r4, pc}
0x100b7942  00bf        nop      
0x100b7944  0c1f        subs     r4, r1, #4
0x100b7946  0020        movs     r0, #0
0x100b7948  b532        adds     r2, #0xb5
0x100b794a  0a00        movs     r2, r1
