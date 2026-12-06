0x100b8664  70b5        push     {r4, r5, r6, lr}
0x100b8666  0546        mov      r5, r0
0x100b8668  fff7bcfe    bl       #0x100b83e4
0x100b866c  0446        mov      r4, r0
0x100b866e  90b9        cbnz     r0, #0x100b8696
0x100b8670  0a4a        ldr      r2, [pc, #0x28]
0x100b8672  2b68        ldr      r3, [r5]
0x100b8674  1668        ldr      r6, [r2]
0x100b8676  06ebc316    add.w    r6, r6, r3, lsl #7
0x100b867a  02f02bfb    bl       #0x100bacd4
0x100b867e  0546        mov      r5, r0
0x100b8680  3046        mov      r0, r6
0x100b8682  fef7cbf9    bl       #0x100b6a1c
0x100b8686  2846        mov      r0, r5
0x100b8688  02f02cfb    bl       #0x100bace4
0x100b868c  044b        ldr      r3, [pc, #0x10]
0x100b868e  1b68        ldr      r3, [r3]
0x100b8690  0bb1        cbz      r3, #0x100b8696
0x100b8692  fef791fd    bl       #0x100b71b8
0x100b8696  2046        mov      r0, r4
0x100b8698  70bd        pop      {r4, r5, r6, pc}
0x100b869a  00bf        nop      
