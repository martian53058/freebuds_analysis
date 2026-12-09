10160c88 73b5     push      {r0, r1, r4, r5, r6, lr}
10160c8a 0446     mov       r4, r0
10160c8c 1646     mov       r6, r2
10160c8e 0d46     mov       r5, r1
10160c90 0029     cmp       r1, #0
10160c92 36d0     beq       #0x10160d02
10160c94 002a     cmp       r2, #0
10160c96 34d0     beq       #0x10160d02
10160c98 fbf7dcfb bl        #0x1015c454
10160c9c 0c23     movs      r3, #0xc
10160c9e 2246     mov       r2, r4
10160ca0 1946     mov       r1, r3
10160ca2 6df001fd bl        #0x101ce6a8
10160ca6 0446     mov       r4, r0
10160ca8 40b1     cbz       r0, #0x10160cbc
10160caa 0122     movs      r2, #1
10160cac 0346     mov       r3, r0
10160cae 1649     ldr       r1, [pc, #0x58] ; [10160d08]=0001f511
10160cb0 1648     ldr       r0, [pc, #0x58] ; [10160d0c]=ff028984
10160cb2 02b0     add       sp, #8
10160cb4 bde87040 pop.w     {r4, r5, r6, lr}
10160cb8 6df0debc b.w       #0x101ce678
10160cbc 0196     str       r6, [sp, #4]
10160cbe 6b78     ldrb      r3, [r5, #1]
10160cc0 0122     movs      r2, #1
10160cc2 0093     str       r3, [sp]
10160cc4 2b78     ldrb      r3, [r5]
10160cc6 1248     ldr       r0, [pc, #0x48] ; [10160d10]=ff0289bd
10160cc8 1249     ldr       r1, [pc, #0x48] ; [10160d14]=0001f533
10160cca 6df0d5fc bl        #0x101ce678
10160cce 2346     mov       r3, r4
10160cd0 6878     ldrb      r0, [r5, #1]
10160cd2 114a     ldr       r2, [pc, #0x44] ; [10160d18]=100f7d48
10160cd4 52f83310 ldr.w     r1, [r2, r3, lsl #3]
10160cd8 8142     cmp       r1, r0
10160cda 08d1     bne       #0x10160cee
10160cdc 3146     mov       r1, r6
10160cde 2846     mov       r0, r5
10160ce0 02ebc303 add.w     r3, r2, r3, lsl #3
10160ce4 5b68     ldr       r3, [r3, #4]
10160ce6 02b0     add       sp, #8
10160ce8 bde87040 pop.w     {r4, r5, r6, lr}
10160cec 1847     bx        r3
10160cee 0133     adds      r3, #1
10160cf0 452b     cmp       r3, #0x45
10160cf2 efd1     bne       #0x10160cd4
10160cf4 fff798ff bl        #0x10160c28
10160cf8 0122     movs      r2, #1
10160cfa 6b78     ldrb      r3, [r5, #1]
10160cfc 0249     ldr       r1, [pc, #8] ; [10160d08]=0001f511
10160cfe 0748     ldr       r0, [pc, #0x1c] ; [10160d1c]=ff028a1f
10160d00 d7e7     b         #0x10160cb2
10160d02 02b0     add       sp, #8
10160d04 70bd     pop       {r4, r5, r6, pc}
