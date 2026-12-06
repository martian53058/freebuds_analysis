0x101aab6c  37b5        push     {r0, r1, r2, r4, r5, lr}
0x101aab6e  0146        mov      r1, r0
0x101aab70  08b9        cbnz     r0, #0x101aab76
0x101aab72  2248        ldr      r0, [pc, #0x88]
0x101aab74  26e0        b        #0x101aabc4
0x101aab76  23f0cffd    bl       #0x101ce718
0x101aab7a  0128        cmp      r0, #1
0x101aab7c  0446        mov      r4, r0
0x101aab7e  26d1        bne      #0x101aabce
0x101aab80  0025        movs     r5, #0
0x101aab82  40f22d12    movw     r2, #0x12d
0x101aab86  1e49        ldr      r1, [pc, #0x78]
0x101aab88  1e48        ldr      r0, [pc, #0x78]
0x101aab8a  23f075fd    bl       #0x101ce678
0x101aab8e  8df80550    strb.w   r5, [sp, #5]
0x101aab92  8df80650    strb.w   r5, [sp, #6]
0x101aab96  8df80440    strb.w   r4, [sp, #4]
0x101aab9a  0198        ldr      r0, [sp, #4]
0x101aab9c  15f014fc    bl       #0x101c03c8
0x101aaba0  40f22d12    movw     r2, #0x12d
0x101aaba4  0346        mov      r3, r0
0x101aaba6  38b1        cbz      r0, #0x101aabb8
0x101aaba8  981d        adds     r0, r3, #6
0x101aabaa  05d0        beq      #0x101aabb8
0x101aabac  1649        ldr      r1, [pc, #0x58]
0x101aabae  1748        ldr      r0, [pc, #0x5c]
0x101aabb0  23f062fd    bl       #0x101ce678
0x101aabb4  0021        movs     r1, #0
0x101aabb6  dce7        b        #0x101aab72
0x101aabb8  1149        ldr      r1, [pc, #0x44]
0x101aabba  1548        ldr      r0, [pc, #0x54]
0x101aabbc  23f05cfd    bl       #0x101ce678
0x101aabc0  0021        movs     r1, #0
0x101aabc2  1448        ldr      r0, [pc, #0x50]
0x101aabc4  03b0        add      sp, #0xc
0x101aabc6  bde83040    pop.w    {r4, r5, lr}
0x101aabca  24f075b8    b.w      #0x101cecb8
0x101aabce  0028        cmp      r0, #0
0x101aabd0  f0d1        bne      #0x101aabb4
0x101aabd2  40f22d12    movw     r2, #0x12d
0x101aabd6  0a49        ldr      r1, [pc, #0x28]
0x101aabd8  0f48        ldr      r0, [pc, #0x3c]
0x101aabda  23f04dfd    bl       #0x101ce678
0x101aabde  15f025fc    bl       #0x101c042c
0x101aabe2  40f22d12    movw     r2, #0x12d
0x101aabe6  0346        mov      r3, r0
0x101aabe8  20b1        cbz      r0, #0x101aabf4
0x101aabea  811d        adds     r1, r0, #6
0x101aabec  02d0        beq      #0x101aabf4
0x101aabee  0649        ldr      r1, [pc, #0x18]
0x101aabf0  0a48        ldr      r0, [pc, #0x28]
0x101aabf2  dde7        b        #0x101aabb0
0x101aabf4  0249        ldr      r1, [pc, #8]
0x101aabf6  0a48        ldr      r0, [pc, #0x28]
0x101aabf8  e0e7        b        #0x101aabbc
0x101aabfa  00bf        nop      
