00090290 37b5     push      {r0, r1, r2, r4, r5, lr}
00090292 0546     mov       r5, r0
00090294 f8b1     cbz       r0, #0x902d6
00090296 1149     ldr       r1, [pc, #0x44] ; [000902dc]=01fa0055
00090298 0e20     movs      r0, #0xe
0009029a c1f789fb bl        #0x519b0
0009029e 0e23     movs      r3, #0xe
000902a0 0022     movs      r2, #0
000902a2 1946     mov       r1, r3
000902a4 0446     mov       r4, r0
000902a6 90f019ff bl        #0x1210dc
000902aa 0e23     movs      r3, #0xe
000902ac 2a46     mov       r2, r5
000902ae 1946     mov       r1, r3
000902b0 2046     mov       r0, r4
000902b2 91f008fa bl        #0x1216c6
000902b6 28b1     cbz       r0, #0x902c4
000902b8 2046     mov       r0, r4
000902ba 03b0     add       sp, #0xc
000902bc bde83040 pop.w     {r4, r5, lr}
000902c0 c1f7b8bb b.w       #0x51a34
000902c4 eef712ff bl        #0x7f0ec
000902c8 0123     movs      r3, #1
000902ca 054a     ldr       r2, [pc, #0x14] ; [000902e0]=0007f129
000902cc 0093     str       r3, [sp]
000902ce 1146     mov       r1, r2
000902d0 2346     mov       r3, r4
000902d2 c2f72bf9 bl        #0x5252c
000902d6 03b0     add       sp, #0xc
000902d8 30bd     pop       {r4, r5, pc}
000902da 00bf     nop       
