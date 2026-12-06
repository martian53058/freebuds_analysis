0x1018a7e8  1fb5        push     {r0, r1, r2, r3, r4, lr}
0x1018a7ea  0c4b        ldr      r3, [pc, #0x30]
0x1018a7ec  0c4a        ldr      r2, [pc, #0x30]
0x1018a7ee  1b68        ldr      r3, [r3]
0x1018a7f0  0393        str      r3, [sp, #0xc]
0x1018a7f2  4ff00003    mov.w    r3, #0
0x1018a7f6  07ca        ldm      r2, {r0, r1, r2}
0x1018a7f8  6b46        mov      r3, sp
0x1018a7fa  83e80700    stm.w    r3, {r0, r1, r2}
0x1018a7fe  1846        mov      r0, r3
0x1018a800  44f08ef9    bl       #0x101ceb20
0x1018a804  054b        ldr      r3, [pc, #0x14]
0x1018a806  1a68        ldr      r2, [r3]
0x1018a808  039b        ldr      r3, [sp, #0xc]
0x1018a80a  5a40        eors     r2, r3
0x1018a80c  4ff00003    mov.w    r3, #0
0x1018a810  01d0        beq      #0x1018a816
0x1018a812  44f009fa    bl       #0x101cec28
0x1018a816  05b0        add      sp, #0x14
0x1018a818  5df804fb    ldr      pc, [sp], #4
0x1018a81c  0c1f        subs     r4, r1, #4
0x1018a81e  0020        movs     r0, #0
0x1018a820  706a        ldr      r0, [r6, #0x24]
0x1018a822  0f10        asrs     r7, r1, #0x20
0x1018a824  2de9f341    push.w   {r0, r1, r4, r5, r6, r7, r8, lr}
0x1018a828  0546        mov      r5, r0
0x1018a82a  0024        movs     r4, #0
0x1018a82c  194e        ldr      r6, [pc, #0x64]
0x1018a82e  1a4f        ldr      r7, [pc, #0x68]
0x1018a830  dff87880    ldr.w    r8, [pc, #0x78]
0x1018a834  3368        ldr      r3, [r6]
0x1018a836  5a68        ldr      r2, [r3, #4]
0x1018a838  a242        cmp      r2, r4
0x1018a83a  08d8        bhi      #0x1018a84e
0x1018a83c  0022        movs     r2, #0
0x1018a83e  1749        ldr      r1, [pc, #0x5c]
0x1018a840  1748        ldr      r0, [pc, #0x5c]
0x1018a842  43f019ff    bl       #0x101ce678
0x1018a846  0020        movs     r0, #0
0x1018a848  02b0        add      sp, #8
0x1018a84a  bde8f081    pop.w    {r4, r5, r6, r7, r8, pc}
0x1018a84e  2344        add      r3, r4
0x1018a850  1b7a        ldrb     r3, [r3, #8]
0x1018a852  43b1        cbz      r3, #0x1018a866
0x1018a854  012b        cmp      r3, #1
0x1018a856  1bd0        beq      #0x1018a890
0x1018a858  0022        movs     r2, #0
0x1018a85a  1249        ldr      r1, [pc, #0x48]
0x1018a85c  1248        ldr      r0, [pc, #0x48]
0x1018a85e  43f00bff    bl       #0x101ce678
0x1018a862  0134        adds     r4, #1
0x1018a864  e6e7        b        #0x1018a834
0x1018a866  0223        movs     r3, #2
0x1018a868  1946        mov      r1, r3
0x1018a86a  2846        mov      r0, r5
0x1018a86c  0193        str      r3, [sp, #4]
0x1018a86e  43f027fe    bl       #0x101ce4c0
0x1018a872  019b        ldr      r3, [sp, #4]
0x1018a874  0028        cmp      r0, #0
0x1018a876  f4d0        beq      #0x1018a862
0x1018a878  3946        mov      r1, r7
0x1018a87a  4046        mov      r0, r8
0x1018a87c  0022        movs     r2, #0
0x1018a87e  43f0fbfe    bl       #0x101ce678
0x1018a882  0023        movs     r3, #0
0x1018a884  0622        movs     r2, #6
0x1018a886  0421        movs     r1, #4
0x1018a888  8120        movs     r0, #0x81
0x1018a88a  b5f787fa    bl       #0x1013fd9c
0x1018a88e  e8e7        b        #0x1018a862
0x1018a890  0423        movs     r3, #4
0x1018a892  e9e7        b        #0x1018a868
0x1018a894  b442        cmp      r4, r6
0x1018a896  2b00        movs     r3, r5
0x1018a898  11f40100    ands     r0, r1, #0x810000
0x1018a89c  30f40100    bics     r0, r0, #0x810000
0x1018a8a0  0a70        strb     r2, [r1]
0x1018a8a2  04ff10f4    vqshl.u8 d15, d0, d4
0x1018a8a6  0100        movs     r1, r0
0x1018a8a8  926f        ldr      r2, [r2, #0x78]
