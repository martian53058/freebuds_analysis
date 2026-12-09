000be914 0423     movs      r3, #4
000be916 13b5     push      {r0, r1, r4, lr}
000be918 0446     mov       r4, r0
000be91a 1946     mov       r1, r3
000be91c 0022     movs      r2, #0
000be91e 0deb0300 add.w     r0, sp, r3
000be922 62f0dbfb bl        #0x1210dc
000be926 48f21a40 movw      r0, #0x841a
000be92a 01a9     add       r1, sp, #4
000be92c 8df80440 strb.w    r4, [sp, #4]
000be930 fff720fb bl        #0xbdf74
000be934 02b0     add       sp, #8
000be936 10bd     pop       {r4, pc}
