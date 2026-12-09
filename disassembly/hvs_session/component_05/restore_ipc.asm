101641dc f0b5     push      {r4, r5, r6, r7, lr}
101641de 304b     ldr       r3, [pc, #0xc0] ; [101642a0]=20001f0c
101641e0 87b0     sub       sp, #0x1c
101641e2 1b68     ldr       r3, [r3]
101641e4 0593     str       r3, [sp, #0x14]
101641e6 4ff00003 mov.w     r3, #0
101641ea 0023     movs      r3, #0
101641ec 0646     mov       r6, r0
101641ee 0c20     movs      r0, #0xc
101641f0 0393     str       r3, [sp, #0xc]
101641f2 0493     str       r3, [sp, #0x10]
101641f4 6af054f9 bl        #0x101ce4a0
101641f8 0446     mov       r4, r0
101641fa 78b9     cbnz      r0, #0x1016421c
101641fc 0122     movs      r2, #1
101641fe 2949     ldr       r1, [pc, #0xa4] ; [101642a4]=0001f510
10164200 2948     ldr       r0, [pc, #0xa4] ; [101642a8]=ff02bbee
10164202 6af039fa bl        #0x101ce678
10164206 4ff0ff30 mov.w     r0, #-1
1016420a 254b     ldr       r3, [pc, #0x94] ; [101642a0]=20001f0c
1016420c 1a68     ldr       r2, [r3]
1016420e 059b     ldr       r3, [sp, #0x14]
10164210 5a40     eors      r2, r3
10164212 4ff00003 mov.w     r3, #0
10164216 40d0     beq       #0x1016429a
10164218 6af006fd bl        #0x101cec28
1016421c 0f23     movs      r3, #0xf
1016421e 0827     movs      r7, #8
10164220 0380     strh      r3, [r0]
10164222 4780     strh      r7, [r0, #2]
10164224 8df80c60 strb.w    r6, [sp, #0xc]
10164228 f8f714f9 bl        #0x1015c454
1016422c 0623     movs      r3, #6
1016422e 0246     mov       r2, r0
10164230 1946     mov       r1, r3
10164232 0df10d00 add.w     r0, sp, #0xd
10164236 6af037fa bl        #0x101ce6a8
1016423a 3346     mov       r3, r6
1016423c 0546     mov       r5, r0
1016423e 0122     movs      r2, #1
10164240 1a49     ldr       r1, [pc, #0x68] ; [101642ac]=0001f531
10164242 1b48     ldr       r0, [pc, #0x6c] ; [101642b0]=ff02bc16
10164244 6af018fa bl        #0x101ce678
10164248 3b46     mov       r3, r7
1016424a 3946     mov       r1, r7
1016424c 03aa     add       r2, sp, #0xc
1016424e 201d     adds      r0, r4, #4
10164250 6af02afa bl        #0x101ce6a8
10164254 55ea0003 orrs.w    r3, r5, r0
10164258 08d0     beq       #0x1016426c
1016425a 0122     movs      r2, #1
1016425c 1549     ldr       r1, [pc, #0x54] ; [101642b4]=0001f511
1016425e 1648     ldr       r0, [pc, #0x58] ; [101642b8]=ff02bc3f
10164260 6af00afa bl        #0x101ce678
10164264 2046     mov       r0, r4
10164266 6af077fb bl        #0x101ce958
1016426a cce7     b         #0x10164206
1016426c e9f718fb bl        #0x1014d8a0
10164270 0c23     movs      r3, #0xc
10164272 48f22812 movw      r2, #0x8128
10164276 0093     str       r3, [sp]
10164278 0321     movs      r1, #3
1016427a 2346     mov       r3, r4
1016427c e8f756ff bl        #0x1014d12c
10164280 0546     mov       r5, r0
10164282 28b1     cbz       r0, #0x10164290
10164284 0122     movs      r2, #1
10164286 0749     ldr       r1, [pc, #0x1c] ; [101642a4]=0001f510
10164288 0c48     ldr       r0, [pc, #0x30] ; [101642bc]=ff02bc6a
1016428a 6af0f5f9 bl        #0x101ce678
1016428e e9e7     b         #0x10164264
10164290 2046     mov       r0, r4
10164292 6af061fb bl        #0x101ce958
10164296 2846     mov       r0, r5
10164298 b7e7     b         #0x1016420a
1016429a 07b0     add       sp, #0x1c
1016429c f0bd     pop       {r4, r5, r6, r7, pc}
1016429e 00bf     nop       
