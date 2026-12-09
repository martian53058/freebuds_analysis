000bb96a d4f804b0 ldr.w     fp, [r4, #4]
000bb96e e3f7e1f8 bl        #0x9eb34
000bb972 0546     mov       r5, r0
000bb974 e3f700f9 bl        #0x9eb78
000bb978 2b46     mov       r3, r5
000bb97a 5a46     mov       r2, fp
000bb97c 8d49     ldr       r1, [pc, #0x234] ; [000bbbb4]=53142a33
000bb97e 0090     str       r0, [sp]
000bb980 8d48     ldr       r0, [pc, #0x234] ; [000bbbb8]=ff043bc4
000bb982 88f713fc bl        #0x441ac
000bb986 2579     ldrb      r5, [r4, #4]
000bb988 2846     mov       r0, r5
000bb98a e3f7e9f8 bl        #0x9eb60
000bb98e 2846     mov       r0, r5
000bb990 e3f7f8f8 bl        #0x9eb84
000bb994 2846     mov       r0, r5
000bb996 02f0bdff bl        #0xbe914
000bb99a f8f73bfc bl        #0xb4214
000bb99e f9f707fc bl        #0xb51b0
000bb9a2 e3f7c7f8 bl        #0x9eb34
000bb9a6 0228     cmp       r0, #2
000bb9a8 05d0     beq       #0xbb9b6
000bb9aa e3f7d3f8 bl        #0x9eb54
000bb9ae 0228     cmp       r0, #2
000bb9b0 01d0     beq       #0xbb9b6
000bb9b2 fef777ff bl        #0xba8a4
