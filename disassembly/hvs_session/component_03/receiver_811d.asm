000bdc24 38b5     push      {r3, r4, r5, lr}
000bdc26 0446     mov       r4, r0
000bdc28 70b1     cbz       r0, #0xbdc48
000bdc2a 0b49     ldr       r1, [pc, #0x2c] ; [000bdc58]=01730399
000bdc2c 0c20     movs      r0, #0xc
000bdc2e 93f7bffe bl        #0x519b0
000bdc32 0c23     movs      r3, #0xc
000bdc34 2246     mov       r2, r4
000bdc36 1946     mov       r1, r3
000bdc38 0546     mov       r5, r0
000bdc3a 63f044fd bl        #0x1216c6
000bdc3e 0446     mov       r4, r0
000bdc40 20b1     cbz       r0, #0xbdc4c
000bdc42 2846     mov       r0, r5
000bdc44 93f7f6fe bl        #0x51a34
000bdc48 0120     movs      r0, #1
000bdc4a 04e0     b         #0xbdc56
000bdc4c 8220     movs      r0, #0x82
000bdc4e 2946     mov       r1, r5
000bdc50 fff750fd bl        #0xbd6f4
000bdc54 2046     mov       r0, r4
000bdc56 38bd     pop       {r3, r4, r5, pc}
