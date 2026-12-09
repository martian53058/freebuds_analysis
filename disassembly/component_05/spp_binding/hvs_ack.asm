101642c0 30b5     push     {r4, r5, lr}
101642c2 1e4b     ldr      r3, [pc, #0x78]
101642c4 89b0     sub      sp, #0x24
101642c6 8df80f00 strb.w   r0, [sp, #0xf]
101642ca 1b68     ldr      r3, [r3]
101642cc 0793     str      r3, [sp, #0x1c]
101642ce 4ff00003 mov.w    r3, #0
101642d2 0023     movs     r3, #0
101642d4 0122     movs     r2, #1
101642d6 1a49     ldr      r1, [pc, #0x68]
101642d8 adf81230 strh.w   r3, [sp, #0x12]
101642dc 0346     mov      r3, r0
101642de 1948     ldr      r0, [pc, #0x64]
101642e0 6af0caf9 bl       #0x101ce678
101642e4 0223     movs     r3, #2
101642e6 0125     movs     r5, #1
101642e8 8df81430 strb.w   r3, [sp, #0x14]
101642ec 0df10f03 add.w    r3, sp, #0xf
101642f0 0693     str      r3, [sp, #0x18]
101642f2 0df11203 add.w    r3, sp, #0x12
101642f6 0093     str      r3, [sp]
101642f8 5821     movs     r1, #0x58
101642fa 2b46     mov      r3, r5
101642fc 2b20     movs     r0, #0x2b
101642fe 05aa     add      r2, sp, #0x14
10164300 adf81650 strh.w   r5, [sp, #0x16]
10164304 fcf74efe bl       #0x10160fa4
10164308 0446     mov      r4, r0
1016430a 68b9     cbnz     r0, #0x10164328
1016430c 2a46     mov      r2, r5
1016430e 0e49     ldr      r1, [pc, #0x38]
10164310 0e48     ldr      r0, [pc, #0x38]
10164312 6af0b1f9 bl       #0x101ce678
10164316 094b     ldr      r3, [pc, #0x24]
10164318 1a68     ldr      r2, [r3]
1016431a 079b     ldr      r3, [sp, #0x1c]
1016431c 5a40     eors     r2, r3
1016431e 4ff00003 mov.w    r3, #0
10164322 09d0     beq      #0x10164338
10164324 6af080fc bl       #0x101cec28
10164328 bdf81210 ldrh.w   r1, [sp, #0x12]
1016432c f9f73efc bl       #0x1015dbac
10164330 2046     mov      r0, r4
10164332 6af011fb bl       #0x101ce958
10164336 eee7     b        #0x10164316
10164338 09b0     add      sp, #0x24
1016433a 30bd     pop      {r4, r5, pc}
