0x100db9f0  dff7ecff    bl       #0x100bb9cc
0x100db9f4  244b        ldr      r3, [pc, #0x90]
0x100db9f6  0924        movs     r4, #9
0x100db9f8  0093        str      r3, [sp]
0x100db9fa  4ff4c063    mov.w    r3, #0x600
0x100db9fe  0593        str      r3, [sp, #0x14]
0x100dba00  224b        ldr      r3, [pc, #0x88]
0x100dba02  0694        str      r4, [sp, #0x18]
0x100dba04  da68        ldr      r2, [r3, #0xc]
0x100dba06  1968        ldr      r1, [r3]
0x100dba08  501e        subs     r0, r2, #1
0x100dba0a  0842        tst      r0, r1
0x100dba0c  0ad0        beq      #0x100dba24
0x100dba0e  4ff0ff30    mov.w    r0, #-1
0x100dba12  1c4b        ldr      r3, [pc, #0x70]
0x100dba14  1a68        ldr      r2, [r3]
0x100dba16  099b        ldr      r3, [sp, #0x24]
0x100dba18  5a40        eors     r2, r3
0x100dba1a  4ff00003    mov.w    r3, #0
0x100dba1e  2fd0        beq      #0x100dba80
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
0x100dbac0  4bb9        cbnz     r3, #0x100dbad6
0x100dbac2  4368        ldr      r3, [r0, #4]
0x100dbac4  3bb9        cbnz     r3, #0x100dbad6
0x100dbac6  8368        ldr      r3, [r0, #8]
0x100dbac8  2bb9        cbnz     r3, #0x100dbad6
0x100dbaca  c368        ldr      r3, [r0, #0xc]
0x100dbacc  002b        cmp      r3, #0
0x100dbace  14bf        ite      ne
0x100dbad0  0120        movne    r0, #1
0x100dbad2  0220        moveq    r0, #2
0x100dbad4  7047        bx       lr
0x100dbad6  0120        movs     r0, #1
0x100dbad8  7047        bx       lr
0x100dbada  0428        cmp      r0, #4
0x100dbadc  23d8        bhi      #0x100dbb26
0x100dbade  dfe800f0    tbb      [pc, r0]
0x100dbae2  030a        lsrs     r3, r0, #8
0x100dbae4  0f17        asrs     r7, r1, #0x1c
0x100dbae6  1e00        movs     r6, r3
0x100dbae8  0129        cmp      r1, #1
0x100dbaea  07d0        beq      #0x100dbafc
0x100dbaec  0039        subs     r1, #0
0x100dbaee  18bf        it       ne
0x100dbaf0  0121        movne    r1, #1
0x100dbaf2  4842        rsbs     r0, r1, #0
0x100dbaf4  7047        bx       lr
0x100dbaf6  4b1e        subs     r3, r1, #1
0x100dbaf8  012b        cmp      r3, #1
0x100dbafa  f7d8        bhi      #0x100dbaec
0x100dbafc  0120        movs     r0, #1
0x100dbafe  7047        bx       lr
0x100dbb00  0229        cmp      r1, #2
0x100dbb02  fbd0        beq      #0x100dbafc
0x100dbb04  0129        cmp      r1, #1
0x100dbb06  4ff0ff30    mov.w    r0, #-1
0x100dbb0a  98bf        it       ls
0x100dbb0c  0020        movls    r0, #0
0x100dbb0e  7047        bx       lr
