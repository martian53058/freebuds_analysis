0x100990bc  534b        ldr      r3, [pc, #0x14c]
0x100990be  5b5d        ldrb     r3, [r3, r5]
0x100990c0  23b9        cbnz     r3, #0x100990cc
0x100990c2  2b46        mov      r3, r5
0x100990c4  0222        movs     r2, #2
0x100990c6  4f49        ldr      r1, [pc, #0x13c]
0x100990c8  5148        ldr      r0, [pc, #0x144]
0x100990ca  efe7        b        #0x100990ac
0x100990cc  5340        eors     r3, r2
0x100990ce  db07        lsls     r3, r3, #0x1f
0x100990d0  08d5        bpl      #0x100990e4
0x100990d2  2b46        mov      r3, r5
0x100990d4  0222        movs     r2, #2
0x100990d6  4b49        ldr      r1, [pc, #0x12c]
0x100990d8  4e48        ldr      r0, [pc, #0x138]
0x100990da  00f00bfa    bl       #0x100994f4
0x100990de  6ff00204    mvn      r4, #2
0x100990e2  e7e7        b        #0x100990b4
0x100990e4  1146        mov      r1, r2
0x100990e6  2846        mov      r0, r5
0x100990e8  fff752fd    bl       #0x10098b90
0x100990ec  0028        cmp      r0, #0
0x100990ee  40f08580    bne.w    #0x100991fc
0x100990f2  0220        movs     r0, #2
0x100990f4  02f0b6f8    bl       #0x1009b264
0x100990f8  474b        ldr      r3, [pc, #0x11c]
0x100990fa  3146        mov      r1, r6
0x100990fc  53f82530    ldr.w    r3, [r3, r5, lsl #2]
0x10099100  2846        mov      r0, r5
0x10099102  002b        cmp      r3, #0
0x10099104  54d0        beq      #0x100991b0
0x10099106  dff83481    ldr.w    r8, [pc, #0x134]
0x1009910a  58f82530    ldr.w    r3, [r8, r5, lsl #2]
0x1009910e  002b        cmp      r3, #0
0x10099110  4ed0        beq      #0x100991b0
0x10099112  fff701fd    bl       #0x10098b18
0x10099116  0446        mov      r4, r0
0x10099118  40b1        cbz      r0, #0x1009912c
0x1009911a  2b46        mov      r3, r5
0x1009911c  0222        movs     r2, #2
0x1009911e  3949        ldr      r1, [pc, #0xe4]
0x10099120  3e48        ldr      r0, [pc, #0xf8]
0x10099122  00f0e7f9    bl       #0x100994f4
0x10099126  6ff00104    mvn      r4, #1
0x1009912a  0be0        b        #0x10099144
0x1009912c  f368        ldr      r3, [r6, #0xc]
0x1009912e  b3f5806f    cmp.w    r3, #0x400
0x10099132  16d9        bls      #0x10099162
0x10099134  2b46        mov      r3, r5
0x10099136  0222        movs     r2, #2
0x10099138  3249        ldr      r1, [pc, #0xc8]
0x1009913a  3948        ldr      r0, [pc, #0xe4]
0x1009913c  00f0daf9    bl       #0x100994f4
0x10099140  6ff00304    mvn      r4, #3
0x10099144  0220        movs     r0, #2
0x10099146  02f0a7f8    bl       #0x1009b298
0x1009914a  2cb1        cbz      r4, #0x10099158
0x1009914c  0023        movs     r3, #0
0x1009914e  0c22        movs     r2, #0xc
0x10099150  0421        movs     r1, #4
0x10099152  8120        movs     r0, #0x81
0x10099154  4df054ff    bl       #0x100e7000
0x10099158  3946        mov      r1, r7
0x1009915a  2846        mov      r0, r5
0x1009915c  fff7f4fc    bl       #0x10098b48
0x10099160  a8e7        b        #0x100990b4
0x10099162  2846        mov      r0, r5
0x10099164  317c        ldrb     r1, [r6, #0x10]
0x10099166  0bf0cffe    bl       #0x100a4f08
0x1009916a  40b1        cbz      r0, #0x1009917e
0x1009916c  2b46        mov      r3, r5
0x1009916e  0222        movs     r2, #2
0x10099170  0446        mov      r4, r0
0x10099172  0090        str      r0, [sp]
0x10099174  2b49        ldr      r1, [pc, #0xac]
0x10099176  2c48        ldr      r0, [pc, #0xb0]
0x10099178  00f0bcf9    bl       #0x100994f4
0x1009917c  e2e7        b        #0x10099144
0x1009917e  58f82580    ldr.w    r8, [r8, r5, lsl #2]
0x10099182  f368        ldr      r3, [r6, #0xc]
0x10099184  2846        mov      r0, r5
0x10099186  0093        str      r3, [sp]
0x10099188  3279        ldrb     r2, [r6, #4]
0x1009918a  4346        mov      r3, r8
0x1009918c  3168        ldr      r1, [r6]
0x1009918e  0cf0c7f8    bl       #0x100a5320
0x10099192  30b1        cbz      r0, #0x100991a2
0x10099194  0446        mov      r4, r0
0x10099196  0090        str      r0, [sp]
0x10099198  2b46        mov      r3, r5
0x1009919a  0222        movs     r2, #2
0x1009919c  2149        ldr      r1, [pc, #0x84]
0x1009919e  2348        ldr      r0, [pc, #0x8c]
0x100991a0  eae7        b        #0x10099178
0x100991a2  f368        ldr      r3, [r6, #0xc]
0x100991a4  4246        mov      r2, r8
0x100991a6  1946        mov      r1, r3
0x100991a8  b068        ldr      r0, [r6, #8]
0x100991aa  25f054fc    bl       #0x100bea56
0x100991ae  c9e7        b        #0x10099144
0x100991b0  fff7b2fc    bl       #0x10098b18
0x100991b4  0446        mov      r4, r0
0x100991b6  20b1        cbz      r0, #0x100991c2
0x100991b8  2b46        mov      r3, r5
0x100991ba  0222        movs     r2, #2
0x100991bc  1149        ldr      r1, [pc, #0x44]
0x100991be  1c48        ldr      r0, [pc, #0x70]
0x100991c0  afe7        b        #0x10099122
0x100991c2  2846        mov      r0, r5
0x100991c4  317c        ldrb     r1, [r6, #0x10]
0x100991c6  0bf09ffe    bl       #0x100a4f08
0x100991ca  30b1        cbz      r0, #0x100991da
0x100991cc  0446        mov      r4, r0
0x100991ce  0090        str      r0, [sp]
0x100991d0  2b46        mov      r3, r5
0x100991d2  0222        movs     r2, #2
0x100991d4  1349        ldr      r1, [pc, #0x4c]
0x100991d6  1748        ldr      r0, [pc, #0x5c]
0x100991d8  cee7        b        #0x10099178
0x100991da  f368        ldr      r3, [r6, #0xc]
0x100991dc  2846        mov      r0, r5
0x100991de  0093        str      r3, [sp]
0x100991e0  3279        ldrb     r2, [r6, #4]
0x100991e2  b368        ldr      r3, [r6, #8]
0x100991e4  3168        ldr      r1, [r6]
0x100991e6  0bf053ff    bl       #0x100a5090
0x100991ea  0028        cmp      r0, #0
0x100991ec  aad0        beq      #0x10099144
0x100991ee  0446        mov      r4, r0
0x100991f0  0090        str      r0, [sp]
0x100991f2  2b46        mov      r3, r5
0x100991f4  0222        movs     r2, #2
0x100991f6  0b49        ldr      r1, [pc, #0x2c]
0x100991f8  0f48        ldr      r0, [pc, #0x3c]
0x100991fa  bde7        b        #0x10099178
0x100991fc  6ff00304    mvn      r4, #3
0x10099200  58e7        b        #0x100990b4
0x10099202  00bf        nop      
