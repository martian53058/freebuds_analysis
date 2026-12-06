0x100bea56  8b42        cmp      r3, r1
0x100bea58  10b5        push     {r4, lr}
0x100bea5a  1446        mov      r4, r2
0x100bea5c  0ed8        bhi      #0x100bea7c
0x100bea5e  68b1        cbz      r0, #0x100bea7c
0x100bea60  62b1        cbz      r2, #0x100bea7c
0x100bea62  0029        cmp      r1, #0
0x100bea64  0adb        blt      #0x100bea7c
0x100bea66  4bb1        cbz      r3, #0x100bea7c
0x100bea68  9042        cmp      r0, r2
0x100bea6a  02d9        bls      #0x100bea72
0x100bea6c  1a44        add      r2, r3
0x100bea6e  9042        cmp      r0, r2
0x100bea70  09d2        bhs      #0x100bea86
0x100bea72  a042        cmp      r0, r4
0x100bea74  02d2        bhs      #0x100bea7c
0x100bea76  c218        adds     r2, r0, r3
0x100bea78  9442        cmp      r4, r2
0x100bea7a  04d2        bhs      #0x100bea86
0x100bea7c  2246        mov      r2, r4
0x100bea7e  bde81040    pop.w    {r4, lr}
0x100bea82  fff7bfbf    b.w      #0x100bea04
0x100bea86  1a46        mov      r2, r3
0x100bea88  2146        mov      r1, r4
0x100bea8a  fcf777ff    bl       #0x100bb97c
0x100bea8e  0020        movs     r0, #0
0x100bea90  10bd        pop      {r4, pc}
0x100bea92  0029        cmp      r1, #0
0x100bea94  10b5        push     {r4, lr}
0x100bea96  1cdd        ble      #0x100bead2
0x100bea98  e8b1        cbz      r0, #0x100bead6
0x100bea9a  12b9        cbnz     r2, #0x100beaa2
0x100bea9c  0270        strb     r2, [r0]
0x100bea9e  9620        movs     r0, #0x96
0x100beaa0  10bd        pop      {r4, pc}
0x100beaa2  002b        cmp      r3, #0
0x100beaa4  03da        bge      #0x100beaae
0x100beaa6  0023        movs     r3, #0
0x100beaa8  0370        strb     r3, [r0]
0x100beaaa  a220        movs     r0, #0xa2
0x100beaac  f8e7        b        #0x100beaa0
0x100beaae  0ad0        beq      #0x100beac6
0x100beab0  013a        subs     r2, #1
0x100beab2  cc1a        subs     r4, r1, r3
0x100beab4  12f9013f    ldrsb    r3, [r2, #1]!
0x100beab8  43b1        cbz      r3, #0x100beacc
0x100beaba  0029        cmp      r1, #0
0x100beabc  f3d0        beq      #0x100beaa6
0x100beabe  8c42        cmp      r4, r1
0x100beac0  02d0        beq      #0x100beac8
0x100beac2  0139        subs     r1, #1
0x100beac4  f6e7        b        #0x100beab4
0x100beac6  0370        strb     r3, [r0]
0x100beac8  0020        movs     r0, #0
0x100beaca  e9e7        b        #0x100beaa0
0x100beacc  0029        cmp      r1, #0
0x100beace  fbd1        bne      #0x100beac8
0x100bead0  e9e7        b        #0x100beaa6
0x100bead2  2220        movs     r0, #0x22
0x100bead4  e4e7        b        #0x100beaa0
0x100bead6  1620        movs     r0, #0x16
0x100bead8  e2e7        b        #0x100beaa0
0x100beada  0029        cmp      r1, #0
0x100beadc  70b5        push     {r4, r5, r6, lr}
0x100beade  0646        mov      r6, r0
0x100beae0  1446        mov      r4, r2
0x100beae2  37dd        ble      #0x100beb54
0x100beae4  b0b3        cbz      r0, #0x100beb54
0x100beae6  aab3        cbz      r2, #0x100beb54
0x100beae8  002b        cmp      r3, #0
0x100beaea  33dd        ble      #0x100beb54
0x100beaec  9942        cmp      r1, r3
0x100beaee  10d8        bhi      #0x100beb12
0x100beaf0  1346        mov      r3, r2
0x100beaf2  5018        adds     r0, r2, r1
0x100beaf4  1d46        mov      r5, r3
0x100beaf6  95f90020    ldrsb.w  r2, [r5]
0x100beafa  0133        adds     r3, #1
0x100beafc  12b1        cbz      r2, #0x100beb04
0x100beafe  9842        cmp      r0, r3
0x100beb00  1d46        mov      r5, r3
0x100beb02  f7d1        bne      #0x100beaf4
0x100beb04  2d1b        subs     r5, r5, r4
0x100beb06  8d42        cmp      r5, r1
0x100beb08  0dd1        bne      #0x100beb26
0x100beb0a  0023        movs     r3, #0
0x100beb0c  a220        movs     r0, #0xa2
0x100beb0e  3370        strb     r3, [r6]
0x100beb10  70bd        pop      {r4, r5, r6, pc}
0x100beb12  1344        add      r3, r2
0x100beb14  1546        mov      r5, r2
0x100beb16  95f90010    ldrsb.w  r1, [r5]
0x100beb1a  0132        adds     r2, #1
0x100beb1c  11b1        cbz      r1, #0x100beb24
0x100beb1e  9a42        cmp      r2, r3
0x100beb20  1546        mov      r5, r2
0x100beb22  f7d1        bne      #0x100beb14
0x100beb24  2d1b        subs     r5, r5, r4
0x100beb26  a642        cmp      r6, r4
0x100beb28  0ad9        bls      #0x100beb40
0x100beb2a  6319        adds     r3, r4, r5
0x100beb2c  9e42        cmp      r6, r3
0x100beb2e  17d9        bls      #0x100beb60
0x100beb30  2a46        mov      r2, r5
0x100beb32  2146        mov      r1, r4
0x100beb34  3046        mov      r0, r6
0x100beb36  fcf721ff    bl       #0x100bb97c
0x100beb3a  0020        movs     r0, #0
0x100beb3c  7055        strb     r0, [r6, r5]
0x100beb3e  e7e7        b        #0x100beb10
0x100beb40  06d2        bhs      #0x100beb50
0x100beb42  7319        adds     r3, r6, r5
0x100beb44  9c42        cmp      r4, r3
0x100beb46  f3d8        bhi      #0x100beb30
0x100beb48  0023        movs     r3, #0
0x100beb4a  b620        movs     r0, #0xb6
0x100beb4c  3370        strb     r3, [r6]
0x100beb4e  dfe7        b        #0x100beb10
0x100beb50  eed0        beq      #0x100beb30
0x100beb52  f9e7        b        #0x100beb48
0x100beb54  2246        mov      r2, r4
0x100beb56  3046        mov      r0, r6
0x100beb58  bde87040    pop.w    {r4, r5, r6, lr}
0x100beb5c  fff799bf    b.w      #0x100bea92
0x100beb60  a642        cmp      r6, r4
0x100beb62  eed3        blo      #0x100beb42
0x100beb64  f0e7        b        #0x100beb48
0x100beb66  38b5        push     {r3, r4, r5, lr}
0x100beb68  0c46        mov      r4, r1
0x100beb6a  1146        mov      r1, r2
0x100beb6c  221e        subs     r2, r4, #0
0x100beb6e  12db        blt      #0x100beb96
0x100beb70  30b1        cbz      r0, #0x100beb80
0x100beb72  9a42        cmp      r2, r3
0x100beb74  0dd3        blo      #0x100beb92
