000bdf74 38b5     push      {r3, r4, r5, lr}
000bdf76 0446     mov       r4, r0
000bdf78 0d46     mov       r5, r1
000bdf7a 0246     mov       r2, r0
000bdf7c 0449     ldr       r1, [pc, #0x10] ; [000bdf90]=53203241
000bdf7e 0548     ldr       r0, [pc, #0x14] ; [000bdf94]=ff044ca9
000bdf80 86f714f9 bl        #0x441ac
000bdf84 2946     mov       r1, r5
000bdf86 2046     mov       r0, r4
000bdf88 bde83840 pop.w     {r3, r4, r5, lr}
000bdf8c fff7d2b9 b.w       #0xbd334
