0x10097b5c  27f0a9fd    bl       #0x100bf6b2
0x10097b60  0646        mov      r6, r0
0x10097b62  2060        str      r0, [r4]
0x10097b64  48b9        cbnz     r0, #0x10097b7a
0x10097b66  0246        mov      r2, r0
0x10097b68  3649        ldr      r1, [pc, #0xd8]
0x10097b6a  3748        ldr      r0, [pc, #0xdc]
0x10097b6c  01f0c2fc    bl       #0x100994f4
0x10097b70  e660        str      r6, [r4, #0xc]
0x10097b72  0120        movs     r0, #1
0x10097b74  03b0        add      sp, #0xc
0x10097b76  bde8f083    pop.w    {r4, r5, r6, r7, r8, sb, pc}
0x10097b7a  4ff4a873    mov.w    r3, #0x150
0x10097b7e  2a46        mov      r2, r5
0x10097b80  1946        mov      r1, r3
0x10097b82  26f0f0ff    bl       #0x100beb66
0x10097b86  3046        mov      r0, r6
0x10097b88  4ff036fa    bl       #0x100e6ff8
0x10097b8c  3b46        mov      r3, r7
0x10097b8e  4246        mov      r2, r8
0x10097b90  1021        movs     r1, #0x10
0x10097b92  06f58c70    add.w    r0, r6, #0x118
0x10097b96  26f05eff    bl       #0x100bea56
0x10097b9a  28b1        cbz      r0, #0x10097ba8
0x10097b9c  2068        ldr      r0, [r4]
0x10097b9e  27f07dfd    bl       #0x100bf69c
0x10097ba2  2560        str      r5, [r4]
0x10097ba4  e560        str      r5, [r4, #0xc]
0x10097ba6  e4e7        b        #0x10097b72
0x10097ba8  4ff4a873    mov.w    r3, #0x150
0x10097bac  c6f82871    str.w    r7, [r6, #0x128]
0x10097bb0  e360        str      r3, [r4, #0xc]
0x10097bb2  2660        str      r6, [r4]
0x10097bb4  c4f80890    str.w    sb, [r4, #8]
0x10097bb8  2071        strb     r0, [r4, #4]
0x10097bba  dbe7        b        #0x10097b74
0x10097bbc  012d        cmp      r5, #1
0x10097bbe  bbd1        bne      #0x10097b38
0x10097bc0  b8f1000f    cmp.w    r8, #0
0x10097bc4  b8d0        beq      #0x10097b38
0x10097bc6  ff00        lsls     r7, r7, #3
0x10097bc8  802f        cmp      r7, #0x80
0x10097bca  05d0        beq      #0x10097bd8
0x10097bcc  0022        movs     r2, #0
0x10097bce  1d49        ldr      r1, [pc, #0x74]
0x10097bd0  1e48        ldr      r0, [pc, #0x78]
0x10097bd2  01f08ffc    bl       #0x100994f4
0x10097bd6  afe7        b        #0x10097b38
0x10097bd8  4ff4f070    mov.w    r0, #0x1e0
0x10097bdc  27f069fd    bl       #0x100bf6b2
0x10097be0  0646        mov      r6, r0
0x10097be2  2060        str      r0, [r4]
0x10097be4  28b9        cbnz     r0, #0x10097bf2
0x10097be6  0246        mov      r2, r0
0x10097be8  1649        ldr      r1, [pc, #0x58]
0x10097bea  1948        ldr      r0, [pc, #0x64]
0x10097bec  01f082fc    bl       #0x100994f4
0x10097bf0  bfe7        b        #0x10097b72
0x10097bf2  4ff4f073    mov.w    r3, #0x1e0
0x10097bf6  0022        movs     r2, #0
0x10097bf8  1946        mov      r1, r3
0x10097bfa  26f0b4ff    bl       #0x100beb66
0x10097bfe  3046        mov      r0, r6
0x10097c00  4ff0eef9    bl       #0x100e6fe0
0x10097c04  3b46        mov      r3, r7
0x10097c06  4246        mov      r2, r8
0x10097c08  0221        movs     r1, #2
0x10097c0a  3046        mov      r0, r6
0x10097c0c  4ff070fa    bl       #0x100e70f0
0x10097c10  38b1        cbz      r0, #0x10097c22
0x10097c12  2068        ldr      r0, [r4]
0x10097c14  27f042fd    bl       #0x100bf69c
0x10097c18  0022        movs     r2, #0
0x10097c1a  0a49        ldr      r1, [pc, #0x28]
0x10097c1c  0d48        ldr      r0, [pc, #0x34]
0x10097c1e  2260        str      r2, [r4]
0x10097c20  e4e7        b        #0x10097bec
0x10097c22  1023        movs     r3, #0x10
0x10097c24  c6f8d831    str.w    r3, [r6, #0x1d8]
0x10097c28  4ff4f073    mov.w    r3, #0x1e0
0x10097c2c  c6f8b001    str.w    r0, [r6, #0x1b0]
0x10097c30  c6f8c401    str.w    r0, [r6, #0x1c4]
0x10097c34  e360        str      r3, [r4, #0xc]
0x10097c36  2571        strb     r5, [r4, #4]
0x10097c38  9ce7        b        #0x10097b74
0x10097c3a  00bf        nop      
0x10097c3c  32f40100    bics     r0, r2, #0x810000
0x10097c40  6a30        adds     r0, #0x6a
0x10097c42  00ff30f4    vqshl.u8 d15, d16, d0
0x10097c46  0100        movs     r1, r0
0x10097c48  9630        adds     r0, #0x96
0x10097c4a  00ffb830    vqadd.u8 d3, d16, d24
