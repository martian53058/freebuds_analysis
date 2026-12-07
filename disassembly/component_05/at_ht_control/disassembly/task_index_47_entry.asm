0x1017d1bc  2de9f043    push.w   {r4, r5, r6, r7, r8, sb, lr}
0x1017d1c0  294b        ldr      r3, [pc, #0xa4]
0x1017d1c2  8db0        sub      sp, #0x34
0x1017d1c4  1b68        ldr      r3, [r3]
0x1017d1c6  0b93        str      r3, [sp, #0x2c]
0x1017d1c8  4ff00003    mov.w    r3, #0
0x1017d1cc  51f0dcf9    bl       #0x101ce588
0x1017d1d0  264e        ldr      r6, [pc, #0x98]
0x1017d1d2  274f        ldr      r7, [pc, #0x9c]
0x1017d1d4  dff8a080    ldr.w    r8, [pc, #0xa0]
0x1017d1d8  4ff0ff32    mov.w    r2, #-1
0x1017d1dc  6946        mov      r1, sp
0x1017d1de  2f20        movs     r0, #0x2f
0x1017d1e0  51f02afa    bl       #0x101ce638
0x1017d1e4  0028        cmp      r0, #0
0x1017d1e6  f7d1        bne      #0x1017d1d8
0x1017d1e8  0998        ldr      r0, [sp, #0x24]
0x1017d1ea  0028        cmp      r0, #0
0x1017d1ec  f4d0        beq      #0x1017d1d8
0x1017d1ee  9df80030    ldrb.w   r3, [sp]
0x1017d1f2  bdf82810    ldrh.w   r1, [sp, #0x28]
0x1017d1f6  be2b        cmp      r3, #0xbe
0x1017d1f8  07d0        beq      #0x1017d20a
0x1017d1fa  bf2b        cmp      r3, #0xbf
0x1017d1fc  10d0        beq      #0x1017d220
0x1017d1fe  0122        movs     r2, #1
0x1017d200  3146        mov      r1, r6
0x1017d202  3846        mov      r0, r7
0x1017d204  51f038fa    bl       #0x101ce678
0x1017d208  04e0        b        #0x1017d214
0x1017d20a  0939        subs     r1, #9
0x1017d20c  89b2        uxth     r1, r1
0x1017d20e  0930        adds     r0, #9
0x1017d210  faf700fa    bl       #0x10177614
0x1017d214  0998        ldr      r0, [sp, #0x24]
0x1017d216  51f09ffb    bl       #0x101ce958
0x1017d21a  0023        movs     r3, #0
0x1017d21c  0993        str      r3, [sp, #0x24]
0x1017d21e  dbe7        b        #0x1017d1d8
0x1017d220  857a        ldrb     r5, [r0, #0xa]
0x1017d222  0939        subs     r1, #9
0x1017d224  2b46        mov      r3, r5
0x1017d226  0122        movs     r2, #1
0x1017d228  00f10909    add.w    sb, r0, #9
0x1017d22c  8cb2        uxth     r4, r1
0x1017d22e  1148        ldr      r0, [pc, #0x44]
0x1017d230  4146        mov      r1, r8
0x1017d232  51f021fa    bl       #0x101ce678
0x1017d236  032d        cmp      r5, #3
0x1017d238  09d0        beq      #0x1017d24e
0x1017d23a  042d        cmp      r5, #4
0x1017d23c  0dd0        beq      #0x1017d25a
0x1017d23e  012d        cmp      r5, #1
0x1017d240  e8d1        bne      #0x1017d214
0x1017d242  0222        movs     r2, #2
0x1017d244  2146        mov      r1, r4
0x1017d246  4846        mov      r0, sb
0x1017d248  f9f7b2ff    bl       #0x101771b0
0x1017d24c  e2e7        b        #0x1017d214
0x1017d24e  0222        movs     r2, #2
0x1017d250  2146        mov      r1, r4
0x1017d252  4846        mov      r0, sb
0x1017d254  faf754f8    bl       #0x10177300
0x1017d258  dce7        b        #0x1017d214
0x1017d25a  0222        movs     r2, #2
0x1017d25c  2146        mov      r1, r4
0x1017d25e  4846        mov      r0, sb
0x1017d260  faf798ff    bl       #0x10178194
0x1017d264  d6e7        b        #0x1017d214
0x1017d266  00bf        nop      
0x1017d268  0c1f        subs     r4, r1, #4
0x1017d26a  0020        movs     r0, #0
0x1017d26c  10f50100    adds.w   r0, r0, #0x810000
0x1017d270  e3dd        ble      #0x1017d23a
