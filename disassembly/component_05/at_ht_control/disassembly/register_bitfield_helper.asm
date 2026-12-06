0x101ba164  91faa1f3    rbit     r3, r1
0x101ba168  0029        cmp      r1, #0
0x101ba16a  b3fa83f3    clz      r3, r3
0x101ba16e  08bf        it       eq
0x101ba170  4ff0ff33    moveq.w  r3, #-1
0x101ba174  0133        adds     r3, #1
0x101ba176  012b        cmp      r3, #1
0x101ba178  b8bf        it       lt
0x101ba17a  0123        movlt    r3, #1
0x101ba17c  30b5        push     {r4, r5, lr}
0x101ba17e  044d        ldr      r5, [pc, #0x10]
0x101ba180  013b        subs     r3, #1
0x101ba182  4459        ldr      r4, [r0, r5]
0x101ba184  9a40        lsls     r2, r3
0x101ba186  24ea0101    bic.w    r1, r4, r1
0x101ba18a  0a44        add      r2, r1
0x101ba18c  4251        str      r2, [r0, r5]
0x101ba18e  30bd        pop      {r4, r5, pc}
0x101ba190  0090        str      r0, [sp]
0x101ba192  3758        ldr      r7, [r6, r0]
0x101ba194  08b5        push     {r3, lr}
0x101ba196  0122        movs     r2, #1
0x101ba198  4ff00071    mov.w    r1, #0x2000000
0x101ba19c  4ff4f870    mov.w    r0, #0x1f0
0x101ba1a0  fff7e0ff    bl       #0x101ba164
0x101ba1a4  0122        movs     r2, #1
0x101ba1a6  4ff40051    mov.w    r1, #0x2000
0x101ba1aa  4ff40d70    mov.w    r0, #0x234
0x101ba1ae  fff7d9ff    bl       #0x101ba164
0x101ba1b2  4ff4f870    mov.w    r0, #0x1f0
0x101ba1b6  0122        movs     r2, #1
0x101ba1b8  4ff40011    mov.w    r1, #0x200000
0x101ba1bc  fff7d2ff    bl       #0x101ba164
0x101ba1c0  0122        movs     r2, #1
0x101ba1c2  4ff40001    mov.w    r1, #0x800000
0x101ba1c6  fff7cdff    bl       #0x101ba164
0x101ba1ca  4ff40d70    mov.w    r0, #0x234
0x101ba1ce  0122        movs     r2, #1
0x101ba1d0  4ff40041    mov.w    r1, #0x8000
