000bb8c0 2de9f04f push.w    {r4, r5, r6, r7, r8, sb, sl, fp, lr}
000bb8c4 0446     mov       r4, r0
000bb8c6 0f46     mov       r7, r1
000bb8c8 dff8cc82 ldr.w     r8, [pc, #0x2cc] ; [000bbb98]=53149d31
000bb8cc dff8cc92 ldr.w     sb, [pc, #0x2cc] ; [000bbb9c]=53149433
000bb8d0 dff8cca2 ldr.w     sl, [pc, #0x2cc] ; [000bbba0]=53147f30
000bb8d4 8bb0     sub       sp, #0x2c
000bb8d6 032f     cmp       r7, #3
000bb8d8 0dd9     bls       #0xbb8f6
000bb8da 6388     ldrh      r3, [r4, #2]
000bb8dc 2588     ldrh      r5, [r4]
000bb8de 1e1d     adds      r6, r3, #4
000bb8e0 b6b2     uxth      r6, r6
000bb8e2 b742     cmp       r7, r6
000bb8e4 0ad2     bhs       #0xbb8fc
