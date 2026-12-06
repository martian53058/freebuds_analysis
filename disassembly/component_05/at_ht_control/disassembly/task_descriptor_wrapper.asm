0x100b5184  70b5        push     {r4, r5, r6, lr}
0x100b5186  2f4b        ldr      r3, [pc, #0xbc]
0x100b5188  92b0        sub      sp, #0x48
0x100b518a  0546        mov      r5, r0
0x100b518c  0e46        mov      r6, r1
0x100b518e  1446        mov      r4, r2
0x100b5190  0021        movs     r1, #0
0x100b5192  2422        movs     r2, #0x24
0x100b5194  08a8        add      r0, sp, #0x20
0x100b5196  1b68        ldr      r3, [r3]
0x100b5198  1193        str      r3, [sp, #0x44]
0x100b519a  4ff00003    mov.w    r3, #0
0x100b519e  06f015fc    bl       #0x100bb9cc
0x100b51a2  1c22        movs     r2, #0x1c
0x100b51a4  0021        movs     r1, #0
0x100b51a6  01a8        add      r0, sp, #4
0x100b51a8  06f010fc    bl       #0x100bb9cc
0x100b51ac  05f076ff    bl       #0x100bb09c
0x100b51b0  48b1        cbz      r0, #0x100b51c6
0x100b51b2  0020        movs     r0, #0
0x100b51b4  234b        ldr      r3, [pc, #0x8c]
0x100b51b6  1a68        ldr      r2, [r3]
0x100b51b8  119b        ldr      r3, [sp, #0x44]
0x100b51ba  5a40        eors     r2, r3
0x100b51bc  4ff00003    mov.w    r3, #0
0x100b51c0  3dd0        beq      #0x100b523e
0x100b51c2  0af091fa    bl       #0x100bf6e8
0x100b51c6  002d        cmp      r5, #0
0x100b51c8  f3d0        beq      #0x100b51b2
0x100b51ca  14b9        cbnz     r4, #0x100b51d2
0x100b51cc  1823        movs     r3, #0x18
0x100b51ce  08ac        add      r4, sp, #0x20
0x100b51d0  0e93        str      r3, [sp, #0x38]
0x100b51d2  238b        ldrh     r3, [r4, #0x18]
0x100b51d4  c3f12702    rsb.w    r2, r3, #0x27
0x100b51d8  c3f12603    rsb.w    r3, r3, #0x26
0x100b51dc  9bb2        uxth     r3, r3
0x100b51de  1d2b        cmp      r3, #0x1d
0x100b51e0  92b2        uxth     r2, r2
0x100b51e2  e6d8        bhi      #0x100b51b2
0x100b51e4  2169        ldr      r1, [r4, #0x10]
0x100b51e6  6369        ldr      r3, [r4, #0x14]
0x100b51e8  0195        str      r5, [sp, #4]
0x100b51ea  0396        str      r6, [sp, #0xc]
0x100b51ec  11b3        cbz      r1, #0x100b5234
0x100b51ee  1bb3        cbz      r3, #0x100b5238
0x100b51f0  0491        str      r1, [sp, #0x10]
0x100b51f2  1549        ldr      r1, [pc, #0x54]
0x100b51f4  0593        str      r3, [sp, #0x14]
0x100b51f6  2368        ldr      r3, [r4]
0x100b51f8  6846        mov      r0, sp
0x100b51fa  002b        cmp      r3, #0
0x100b51fc  08bf        it       eq
0x100b51fe  0b46        moveq    r3, r1
0x100b5200  0693        str      r3, [sp, #0x18]
0x100b5202  6368        ldr      r3, [r4, #4]
0x100b5204  01a9        add      r1, sp, #4
0x100b5206  012b        cmp      r3, #1
0x100b5208  08bf        it       eq
0x100b520a  4ff00043    moveq.w  r3, #-0x80000000
0x100b520e  adf80820    strh.w   r2, [sp, #8]
0x100b5212  08bf        it       eq
0x100b5214  0793        streq    r3, [sp, #0x1c]
0x100b5216  03f025fa    bl       #0x100b8664
0x100b521a  0446        mov      r4, r0
0x100b521c  0146        mov      r1, r0
0x100b521e  1f20        movs     r0, #0x1f
0x100b5220  fef79af9    bl       #0x100b3558
0x100b5224  002c        cmp      r4, #0
0x100b5226  c4d1        bne      #0x100b51b2
0x100b5228  084b        ldr      r3, [pc, #0x20]
0x100b522a  1868        ldr      r0, [r3]
0x100b522c  009b        ldr      r3, [sp]
0x100b522e  00ebc310    add.w    r0, r0, r3, lsl #7
0x100b5232  bfe7        b        #0x100b51b4
