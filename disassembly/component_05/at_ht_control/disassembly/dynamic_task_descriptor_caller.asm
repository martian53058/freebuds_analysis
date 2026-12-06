0x100dba20  e3f762fe    bl       #0x100bf6e8
0x100dba24  198a        ldrh     r1, [r3, #0x10]
0x100dba26  5868        ldr      r0, [r3, #4]
0x100dba28  5143        muls     r1, r2, r1
0x100dba2a  8142        cmp      r1, r0
0x100dba2c  efd1        bne      #0x100dba0e
0x100dba2e  598a        ldrh     r1, [r3, #0x12]
0x100dba30  8a42        cmp      r2, r1
0x100dba32  ecd9        bls      #0x100dba0e
0x100dba34  013c        subs     r4, #1
0x100dba36  03f11403    add.w    r3, r3, #0x14
0x100dba3a  e3d1        bne      #0x100dba04
0x100dba3c  bdf7cefd    bl       #0x100995dc
0x100dba40  2046        mov      r0, r4
0x100dba42  d9f7e5fd    bl       #0x100b5610
0x100dba46  124b        ldr      r3, [pc, #0x48]
0x100dba48  1860        str      r0, [r3]
0x100dba4a  0028        cmp      r0, #0
0x100dba4c  dfd0        beq      #0x100dba0e
0x100dba4e  2346        mov      r3, r4
0x100dba50  2246        mov      r2, r4
0x100dba52  0121        movs     r1, #1
0x100dba54  0f48        ldr      r0, [pc, #0x3c]
0x100dba56  d9f703fd    bl       #0x100b5460
0x100dba5a  0f4b        ldr      r3, [pc, #0x3c]
0x100dba5c  1860        str      r0, [r3]
0x100dba5e  0028        cmp      r0, #0
0x100dba60  d5d0        beq      #0x100dba0e
0x100dba62  2146        mov      r1, r4
0x100dba64  6a46        mov      r2, sp
0x100dba66  0d48        ldr      r0, [pc, #0x34]
0x100dba68  d9f78cfb    bl       #0x100b5184
0x100dba6c  0c4c        ldr      r4, [pc, #0x30]
0x100dba6e  2060        str      r0, [r4]
0x100dba70  0028        cmp      r0, #0
0x100dba72  ccd0        beq      #0x100dba0e
0x100dba74  0bf0bcf9    bl       #0x100e6df0
0x100dba78  2068        ldr      r0, [r4]
0x100dba7a  d9f73bfc    bl       #0x100b52f4
0x100dba7e  c8e7        b        #0x100dba12
0x100dba80  0ab0        add      sp, #0x28
0x100dba82  10bd        pop      {r4, pc}
0x100dba84  0c1f        subs     r4, r1, #4
0x100dba86  0020        movs     r0, #0
0x100dba88  cdf80e10    str.w    r1, [sp, #0xe]
0x100dba8c  b018        adds     r0, r6, r2
0x100dba8e  2a00        movs     r2, r5
0x100dba90  3c0c        lsrs     r4, r7, #0x10
0x100dba92  2b00        movs     r3, r5
0x100dba94  0167        str      r1, [r0, #0x70]
0x100dba96  0c00        movs     r4, r1
0x100dba98  580c        lsrs     r0, r3, #0x11
0x100dba9a  2b00        movs     r3, r5
0x100dba9c  4972        strb     r1, [r1, #9]
0x100dba9e  0c00        movs     r4, r1
0x100dbaa0  440c        lsrs     r4, r0, #0x11
0x100dbaa2  2b00        movs     r3, r5
0x100dbaa4  0368        ldr      r3, [r0]
0x100dbaa6  5a1c        adds     r2, r3, #1
0x100dbaa8  0ad1        bne      #0x100dbac0
0x100dbaaa  4368        ldr      r3, [r0, #4]
0x100dbaac  0133        adds     r3, #1
0x100dbaae  12d1        bne      #0x100dbad6
0x100dbab0  8368        ldr      r3, [r0, #8]
0x100dbab2  0133        adds     r3, #1
0x100dbab4  0fd1        bne      #0x100dbad6
0x100dbab6  c068        ldr      r0, [r0, #0xc]
0x100dbab8  0130        adds     r0, #1
0x100dbaba  18bf        it       ne
0x100dbabc  0120        movne    r0, #1
0x100dbabe  7047        bx       lr
