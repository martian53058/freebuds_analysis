0x1017faf8  2de9f04f    push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0x1017fafc  a74b        ldr      r3, [pc, #0x29c]
0x1017fafe  8db0        sub      sp, #0x34
0x1017fb00  1b68        ldr      r3, [r3]
0x1017fb02  0b93        str      r3, [sp, #0x2c]
0x1017fb04  4ff00003    mov.w    r3, #0
0x1017fb08  c31e        subs     r3, r0, #3
0x1017fb0a  012b        cmp      r3, #1
0x1017fb0c  0546        mov      r5, r0
0x1017fb0e  3ad9        bls      #0x1017fb86
0x1017fb10  2e46        mov      r6, r5
0x1017fb12  00f047fc    bl       #0x101803a4
0x1017fb16  0028        cmp      r0, #0
0x1017fb18  47d0        beq      #0x1017fbaa
0x1017fb1a  a14b        ldr      r3, [pc, #0x284]
0x1017fb1c  4ff0ff31    mov.w    r1, #-1
0x1017fb20  1868        ldr      r0, [r3]
0x1017fb22  4ef081fd    bl       #0x101ce628
0x1017fb26  b6f5817f    cmp.w    r6, #0x102
0x1017fb2a  9e4c        ldr      r4, [pc, #0x278]
0x1017fb2c  53d1        bne      #0x1017fbd6
0x1017fb2e  fef7a3fd    bl       #0x1017e678
0x1017fb32  2378        ldrb     r3, [r4]
0x1017fb34  012b        cmp      r3, #1
0x1017fb36  05d1        bne      #0x1017fb44
0x1017fb38  022e        cmp      r6, #2
0x1017fb3a  03d1        bne      #0x1017fb44
0x1017fb3c  4ff030f9    bl       #0x101ceda0
0x1017fb40  994b        ldr      r3, [pc, #0x264]
0x1017fb42  1860        str      r0, [r3]
0x1017fb44  01f0eef8    bl       #0x10180d24
0x1017fb48  637a        ldrb     r3, [r4, #9]
0x1017fb4a  0622        movs     r2, #6
0x1017fb4c  0293        str      r3, [sp, #8]
0x1017fb4e  a379        ldrb     r3, [r4, #6]
0x1017fb50  9649        ldr      r1, [pc, #0x258]
0x1017fb52  cde90003    strd     r0, r3, [sp]
0x1017fb56  3346        mov      r3, r6
0x1017fb58  9548        ldr      r0, [pc, #0x254]
0x1017fb5a  4ef08dfd    bl       #0x101ce678
0x1017fb5e  f3b2        uxtb     r3, r6
0x1017fb60  360a        lsrs     r6, r6, #8
0x1017fb62  a25d        ldrb     r2, [r4, r6]
0x1017fb64  9a42        cmp      r2, r3
0x1017fb66  42d1        bne      #0x1017fbee
0x1017fb68  924a        ldr      r2, [pc, #0x248]
0x1017fb6a  1768        ldr      r7, [r2]
0x1017fb6c  002f        cmp      r7, #0
0x1017fb6e  3cd1        bne      #0x1017fbea
0x1017fb70  9148        ldr      r0, [pc, #0x244]
0x1017fb72  0622        movs     r2, #6
0x1017fb74  9149        ldr      r1, [pc, #0x244]
