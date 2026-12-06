0x10187ab8  2de9f041    push.w   {r4, r5, r6, r7, r8, lr}
0x10187abc  1827        movs     r7, #0x18
0x10187abe  8046        mov      r8, r0
0x10187ac0  0e46        mov      r6, r1
0x10187ac2  1c46        mov      r4, r3
0x10187ac4  0025        movs     r5, #0
0x10187ac6  07fb0237    mla      r7, r7, r2, r3
0x10187aca  bc42        cmp      r4, r7
0x10187acc  02d1        bne      #0x10187ad4
0x10187ace  3570        strb     r5, [r6]
0x10187ad0  bde8f081    pop.w    {r4, r5, r6, r7, r8, pc}
0x10187ad4  2078        ldrb     r0, [r4]
0x10187ad6  1428        cmp      r0, #0x14
0x10187ad8  07d0        beq      #0x10187aea
0x10187ada  46f0a1fe    bl       #0x101ce820
0x10187ade  20b1        cbz      r0, #0x10187aea
0x10187ae0  2378        ldrb     r3, [r4]
0x10187ae2  08f80530    strb.w   r3, [r8, r5]
0x10187ae6  0135        adds     r5, #1
0x10187ae8  edb2        uxtb     r5, r5
0x10187aea  1834        adds     r4, #0x18
0x10187aec  ede7        b        #0x10187aca
0x10187aee  0000        movs     r0, r0
0x10187af0  70b5        push     {r4, r5, r6, lr}
0x10187af2  764b        ldr      r3, [pc, #0x1d8]
0x10187af4  8ab0        sub      sp, #0x28
0x10187af6  0546        mov      r5, r0
0x10187af8  7548        ldr      r0, [pc, #0x1d4]
0x10187afa  1b68        ldr      r3, [r3]
0x10187afc  0993        str      r3, [sp, #0x24]
0x10187afe  4ff00003    mov.w    r3, #0
0x10187b02  b3f7fffd    bl       #0x1013b704
0x10187b06  734c        ldr      r4, [pc, #0x1cc]
0x10187b08  0246        mov      r2, r0
0x10187b0a  0028        cmp      r0, #0
0x10187b0c  54d1        bne      #0x10187bb8
0x10187b0e  7249        ldr      r1, [pc, #0x1c8]
0x10187b10  7248        ldr      r0, [pc, #0x1c8]
0x10187b12  46f0b1fd    bl       #0x101ce678
0x10187b16  0123        movs     r3, #1
0x10187b18  0022        movs     r2, #0
0x10187b1a  2380        strh     r3, [r4]
0x10187b1c  7048        ldr      r0, [pc, #0x1c0]
0x10187b1e  714b        ldr      r3, [pc, #0x1c4]
0x10187b20  1978        ldrb     r1, [r3]
0x10187b22  0632        adds     r2, #6
0x10187b24  1329        cmp      r1, #0x13
0x10187b26  98bf        it       ls
0x10187b28  9c68        ldrls    r4, [r3, #8]
0x10187b2a  03f11803    add.w    r3, r3, #0x18
0x10187b2e  98bf        it       ls
0x10187b30  40f82140    strls.w  r4, [r0, r1, lsl #2]
0x10187b34  122a        cmp      r2, #0x12
0x10187b36  f3d1        bne      #0x10187b20
