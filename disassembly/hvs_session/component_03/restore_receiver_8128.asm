000befd0 6688     ldrh      r6, [r4, #2]
000befd2 082e     cmp       r6, #8
000befd4 a3d1     bne       #0xbef1e
000befd6 2b49     ldr       r1, [pc, #0xac] ; [000bf084]=017306e8
000befd8 3046     mov       r0, r6
000befda 92f7e9fc bl        #0x519b0
000befde 221d     adds      r2, r4, #4
000befe0 3346     mov       r3, r6
000befe2 3146     mov       r1, r6
000befe4 0546     mov       r5, r0
000befe6 62f06efb bl        #0x1216c6
000befea 0446     mov       r4, r0
000befec 0028     cmp       r0, #0
000befee 7ff45baf bne.w     #0xbeea8
000beff2 2946     mov       r1, r5
000beff4 aa20     movs      r0, #0xaa
000beff6 62e7     b         #0xbeebe
